import 'dart:async';

import '../models/backup_data.dart';
import '../models/catatan_servis.dart';
import '../models/dashboard_state.dart';
import '../models/kewajiban.dart';
import '../models/pembayaran.dart';
import '../models/pengaturan_pengingat.dart';
import '../models/penyesuaian.dart';
import '../models/perjanjian_sewa.dart';
import '../repositories/kassewa_repository.dart';
import 'clock.dart';
import 'pengingat_scheduler.dart';

class KasSewaService {
  KasSewaService({
    required KasSewaRepository repository,
    required Clock clock,
    PengingatScheduler? scheduler,
    PengingatScheduler? pengingatScheduler,
    PengingatScheduler? reminderScheduler,
  }) : _repository = repository,
       _clock = clock,
       _scheduler = scheduler ?? pengingatScheduler ?? reminderScheduler;

  final KasSewaRepository _repository;
  final Clock _clock;
  final PengingatScheduler? _scheduler;

  /// Sumber waktu yang sama dengan logika domain, agar UI tidak memakai
  /// jam yang berbeda dari service.
  Clock get clock => _clock;

  static const int tarifDefaultPerPeriode = 600000;
  static const int panjangPeriodeHari = 7;

  Future<DashboardState> lihatDashboard() async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) {
      return const DashboardButuhSetup();
    }

    final hariIni = _clock.today();
    final semuaKewajiban = await _pastikanKewajibanTerbentuk(
      perjanjian,
      hariIni,
    );

    final totalTunggakan = _hitungTotalTunggakan(semuaKewajiban, hariIni);

    if (!perjanjian.aktif) {
      final pembayaran = await _repository.ambilPembayaranUntukPerjanjian(
        perjanjian.id,
      );
      final totalDibayar = pembayaran.fold<int>(0, (sum, p) => sum + p.nominal);
      return DashboardNonaktif(
        perjanjian: perjanjian,
        jumlahPeriode: semuaKewajiban.length,
        totalTunggakan: totalTunggakan,
        totalDibayar: totalDibayar,
      );
    }

    final periodeBerjalan = _periodeBerjalan(semuaKewajiban, hariIni);

    return DashboardAktif(
      perjanjian: perjanjian,
      kewajibanPeriodeBerjalan: periodeBerjalan,
      totalTunggakan: totalTunggakan,
    );
  }

  Future<PerjanjianSewa> buatPerjanjianSewa({
    required DateTime tanggalMulai,
    required int tarifPerPeriode,
    String? namaPemberiSewa,
    String? identitasMobil,
    String? catatan,
  }) async {
    _validasiPerjanjian(
      tanggalMulai: tanggalMulai,
      tarifPerPeriode: tarifPerPeriode,
    );

    final existing = await _repository.ambilPerjanjianAktif();
    if (existing != null) {
      throw StateError('Perjanjian Sewa aktif sudah ada');
    }

    final mulai = _dateOnly(tanggalMulai);
    final perjanjian = PerjanjianSewa(
      id: 'ps_${_dateKey(mulai)}',
      tanggalMulai: mulai,
      tarifPerPeriode: tarifPerPeriode,
      namaPemberiSewa: _normalizeOptional(namaPemberiSewa),
      identitasMobil: _normalizeOptional(identitasMobil),
      catatan: _normalizeOptional(catatan),
      aktif: true,
      perubahanTarif: [
        PerubahanTarif(tanggalBerlaku: mulai, tarifPerPeriode: tarifPerPeriode),
      ],
    );

    await _repository.simpanPerjanjian(perjanjian);
    await _pastikanKewajibanTerbentuk(perjanjian, _clock.today());
    await sinkronkanPengingat();
    return perjanjian;
  }

  void _validasiPerjanjian({
    required DateTime tanggalMulai,
    required int tarifPerPeriode,
  }) {
    if (tarifPerPeriode <= 0) {
      throw ArgumentError('Tarif per periode harus lebih dari 0');
    }
    // tanggalMulai required by type; normalize to date-only.
    final _ = _dateOnly(tanggalMulai);
  }

  Future<List<Kewajiban>> _pastikanKewajibanTerbentuk(
    PerjanjianSewa perjanjian,
    DateTime hariIni,
  ) async {
    var batas = _dateOnly(hariIni);
    if (!perjanjian.aktif && perjanjian.tanggalBerakhir != null) {
      // Perjanjian nonaktif: bentuk periode sampai tanggal berakhir,
      // tidak dibatasi oleh hari ini.
      batas = _dateOnly(perjanjian.tanggalBerakhir!);
    }

    // Determine the last period number that must exist up to "today".
    var nomorTarget = 1;
    var cursor = _dateOnly(perjanjian.tanggalMulai);
    while (true) {
      final selesai = cursor.add(const Duration(days: panjangPeriodeHari - 1));
      if (!batas.isAfter(selesai)) {
        break;
      }
      nomorTarget += 1;
      cursor = cursor.add(const Duration(days: panjangPeriodeHari));
    }

    await _buatKewajibanSampai(perjanjian, nomorTarget);

    await _sinkronkanKewajiban(perjanjian.id);
    final refreshed = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjian.id,
    );
    refreshed.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
    return refreshed;
  }

  Kewajiban _buatKewajibanAwal({
    required PerjanjianSewa perjanjian,
    required int nomorPeriode,
    required DateTime periodeMulai,
    required DateTime periodeSelesai,
  }) {
    final nominal = _tarifUntukPeriode(perjanjian, periodeMulai);
    return Kewajiban(
      id: '${perjanjian.id}_p$nomorPeriode',
      perjanjianId: perjanjian.id,
      nomorPeriode: nomorPeriode,
      periodeMulai: periodeMulai,
      periodeSelesai: periodeSelesai,
      jatuhTempo: periodeSelesai,
      nominalPokok: nominal,
      totalPenyesuaian: 0,
      totalJatuhTempo: nominal,
      totalDialokasikan: 0,
      sisa: nominal,
      status: StatusKewajiban.belumBayar,
    );
  }

  Future<void> _buatKewajibanSampai(
    PerjanjianSewa perjanjian,
    int nomorTarget,
  ) async {
    if (nomorTarget < 1) nomorTarget = 1;
    final maxNomor = _maxNomorPeriode(perjanjian);
    if (maxNomor != null) {
      if (maxNomor <= 0) return;
      if (nomorTarget > maxNomor) nomorTarget = maxNomor;
    }
    final existing = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjian.id,
    );
    final byNomor = {for (final k in existing) k.nomorPeriode: k};

    final generated = <Kewajiban>[];
    var mulai = _dateOnly(perjanjian.tanggalMulai);
    for (var nomor = 1; nomor <= nomorTarget; nomor++) {
      if (!byNomor.containsKey(nomor)) {
        final selesai = mulai.add(const Duration(days: panjangPeriodeHari - 1));
        generated.add(
          _buatKewajibanAwal(
            perjanjian: perjanjian,
            nomorPeriode: nomor,
            periodeMulai: mulai,
            periodeSelesai: selesai,
          ),
        );
      }
      mulai = mulai.add(const Duration(days: panjangPeriodeHari));
    }

    if (generated.isNotEmpty) {
      await _repository.simpanKewajiban(generated);
    }
  }

  Kewajiban _periodeBerjalan(List<Kewajiban> semua, DateTime hariIni) {
    final today = _dateOnly(hariIni);
    for (final k in semua) {
      final mulai = _dateOnly(k.periodeMulai);
      final selesai = _dateOnly(k.periodeSelesai);
      if (!today.isBefore(mulai) && !today.isAfter(selesai)) {
        return k;
      }
    }
    // Fallback: if today is before first period, return first; if after last generated, last.
    return semua.last;
  }

  int _hitungTotalTunggakan(List<Kewajiban> semua, DateTime hariIni) {
    final today = _dateOnly(hariIni);
    var total = 0;
    for (final k in semua) {
      if (k.jatuhTempo.isBefore(today) && k.status != StatusKewajiban.lunas) {
        total += k.sisa;
      }
    }
    return total;
  }

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  int _tarifUntukPeriode(PerjanjianSewa perjanjian, DateTime periodeMulai) {
    if (perjanjian.perubahanTarif.isEmpty) {
      return perjanjian.tarifPerPeriode;
    }
    final tanggal = _dateOnly(periodeMulai);
    PerubahanTarif? chosen;
    for (final r in perjanjian.perubahanTarif) {
      final rb = _dateOnly(r.tanggalBerlaku);
      if (!rb.isAfter(tanggal)) {
        if (chosen == null || !rb.isBefore(_dateOnly(chosen.tanggalBerlaku))) {
          chosen = r;
        }
      }
    }
    return chosen?.tarifPerPeriode ?? perjanjian.tarifPerPeriode;
  }

  int? _maxNomorPeriode(PerjanjianSewa perjanjian) {
    if (perjanjian.aktif || perjanjian.tanggalBerakhir == null) return null;
    final end = _dateOnly(perjanjian.tanggalBerakhir!);
    final start = _dateOnly(perjanjian.tanggalMulai);
    if (end.isBefore(start)) return 0;
    var nomor = 0;
    var cursor = start;
    while (!cursor.isAfter(end)) {
      nomor += 1;
      cursor = cursor.add(const Duration(days: panjangPeriodeHari));
    }
    return nomor;
  }

  static String _dateKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}$m$d';
  }

  /// Id berikutnya dari data tersimpan, bukan counter per proses: setelah
  /// restart, record baru pada tanggal yang sama tidak boleh menimpa yang lama.
  static String _nextId(String prefix, Iterable<String> existingIds) {
    var maxNomor = 0;
    for (final id in existingIds) {
      if (!id.startsWith(prefix)) continue;
      final nomor = int.tryParse(id.substring(prefix.length));
      if (nomor != null && nomor > maxNomor) maxNomor = nomor;
    }
    return '$prefix${maxNomor + 1}';
  }

  static String? _normalizeOptional(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _sinkronkanKewajiban(String perjanjianId) async {
    final kewajibanList = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjianId,
    );
    final payments = await _repository.ambilPembayaranUntukPerjanjian(
      perjanjianId,
    );

    final allocatedTotals = <String, int>{
      for (final k in kewajibanList) k.id: 0,
    };
    for (final p in payments) {
      for (final a in p.alokasi) {
        if (allocatedTotals.containsKey(a.kewajibanId)) {
          allocatedTotals[a.kewajibanId] =
              allocatedTotals[a.kewajibanId]! + a.nominal;
        }
      }
    }

    final semuaPenyesuaian = await _repository.ambilPenyesuaianUntukPerjanjian(
      perjanjianId,
    );
    final penyesuaianByKewajiban = <String, List<Penyesuaian>>{};
    for (final p in semuaPenyesuaian) {
      penyesuaianByKewajiban
          .putIfAbsent(p.kewajibanId, () => <Penyesuaian>[])
          .add(p);
    }

    final updated = <Kewajiban>[];
    var berubah = false;
    for (final k in kewajibanList) {
      final penyesuaianList =
          penyesuaianByKewajiban[k.id] ?? const <Penyesuaian>[];
      final totalPenyesuaian = penyesuaianList.fold<int>(0, (sum, p) {
        return sum +
            (p.tipe == TipePenyesuaian.biayaTambahan ? p.nominal : -p.nominal);
      });
      final totalJatuhTempo = k.nominalPokok + totalPenyesuaian;

      final alloc = allocatedTotals[k.id] ?? 0;
      final sisaRaw = totalJatuhTempo - alloc;
      final sisa = sisaRaw < 0 ? 0 : sisaRaw;
      final StatusKewajiban status;
      if (totalJatuhTempo <= 0) {
        status = StatusKewajiban.lunas;
      } else if (alloc <= 0) {
        status = StatusKewajiban.belumBayar;
      } else if (alloc >= totalJatuhTempo) {
        status = StatusKewajiban.lunas;
      } else {
        status = StatusKewajiban.sebagian;
      }
      final baru = Kewajiban(
        id: k.id,
        perjanjianId: k.perjanjianId,
        nomorPeriode: k.nomorPeriode,
        periodeMulai: k.periodeMulai,
        periodeSelesai: k.periodeSelesai,
        jatuhTempo: k.jatuhTempo,
        nominalPokok: k.nominalPokok,
        totalPenyesuaian: totalPenyesuaian,
        totalJatuhTempo: totalJatuhTempo,
        totalDialokasikan: alloc,
        sisa: sisa,
        status: status,
      );
      updated.add(baru);
      if (!_kewajibanSama(k, baru)) berubah = true;
    }

    if (berubah && updated.isNotEmpty) {
      await _repository.simpanKewajiban(updated);
    }
  }

  bool _kewajibanSama(Kewajiban a, Kewajiban b) =>
      a.id == b.id &&
      a.perjanjianId == b.perjanjianId &&
      a.nomorPeriode == b.nomorPeriode &&
      a.periodeMulai == b.periodeMulai &&
      a.periodeSelesai == b.periodeSelesai &&
      a.jatuhTempo == b.jatuhTempo &&
      a.nominalPokok == b.nominalPokok &&
      a.totalPenyesuaian == b.totalPenyesuaian &&
      a.totalJatuhTempo == b.totalJatuhTempo &&
      a.totalDialokasikan == b.totalDialokasikan &&
      a.sisa == b.sisa &&
      a.status == b.status;

  Future<String> _newPaymentId(DateTime tanggal, String perjanjianId) async {
    final existing = await _repository.ambilPembayaranUntukPerjanjian(
      perjanjianId,
    );
    return _nextId('pay_${_dateKey(tanggal)}_', existing.map((p) => p.id));
  }

  Future<Pembayaran> _catatPembayaranImpl({
    DateTime? tanggalBayar,
    int? nominal,
    String? catatan,
    List<Alokasi>? alokasi,
    List<String>? buktiFoto,
  }) async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) {
      throw StateError('Belum ada Perjanjian Sewa aktif');
    }

    final tgl = _dateOnly(tanggalBayar ?? _clock.today());
    final jumlahResolved = nominal;
    if (jumlahResolved == null || jumlahResolved <= 0) {
      throw ArgumentError('Nominal pembayaran harus lebih dari 0');
    }

    await _pastikanKewajibanTerbentuk(perjanjian, _clock.today());

    final manual = alokasi;

    if (manual != null) {
      final kewajibanList = await _repository.ambilKewajibanUntukPerjanjian(
        perjanjian.id,
      );
      _validasiAlokasi(
        manual,
        jumlahResolved,
        kewajibanList.map((k) => k.id).toSet(),
      );
    }

    final id = await _newPaymentId(tgl, perjanjian.id);

    List<Alokasi> alokasiFinal;
    if (manual != null) {
      alokasiFinal = manual;
    } else {
      final kewajibanList = await _repository.ambilKewajibanUntukPerjanjian(
        perjanjian.id,
      );
      final open =
          kewajibanList.where((k) => k.status != StatusKewajiban.lunas).toList()
            ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
      alokasiFinal = <Alokasi>[];
      var sisa = jumlahResolved;
      for (final k in open) {
        if (sisa <= 0) break;
        final remaining = k.sisa;
        if (remaining <= 0) continue;
        final alloc = remaining < sisa ? remaining : sisa;
        alokasiFinal.add(
          Alokasi(
            id: '${id}_a${k.nomorPeriode}',
            pembayaranId: id,
            kewajibanId: k.id,
            nominal: alloc,
          ),
        );
        sisa -= alloc;
      }
    }

    final fixedAlokasi = <Alokasi>[];
    for (var i = 0; i < alokasiFinal.length; i++) {
      final a = alokasiFinal[i];
      fixedAlokasi.add(
        Alokasi(
          id: a.id.isEmpty ? '${id}_a$i' : a.id,
          pembayaranId: id,
          kewajibanId: a.kewajibanId,
          nominal: a.nominal,
        ),
      );
    }

    final pembayaran = Pembayaran(
      id: id,
      perjanjianId: perjanjian.id,
      tanggalBayar: tgl,
      nominal: jumlahResolved,
      catatan: _normalizeOptional(catatan),
      buktiFoto: buktiFoto ?? const <String>[],
      alokasi: fixedAlokasi,
    );

    await _repository.simpanPembayaran(pembayaran);
    await _sinkronkanKewajiban(perjanjian.id);
    await sinkronkanPengingat();
    return pembayaran;
  }

  Future<Pembayaran> catatPembayaran({
    DateTime? tanggalBayar,
    int? nominal,
    String? catatan,
    List<Alokasi>? alokasi,
    List<String>? buktiFoto,
  }) {
    return _catatPembayaranImpl(
      tanggalBayar: tanggalBayar,
      nominal: nominal,
      catatan: catatan,
      alokasi: alokasi,
      buktiFoto: buktiFoto,
    );
  }

  // ---------- Edit / hapus Pembayaran ----------

  Future<Pembayaran> _editPembayaranImpl({
    Object? first,
    Object? id,
    DateTime? tanggalBayar,
    int? nominal,
    String? catatan,
    List<Alokasi>? alokasi,
    List<String>? buktiFoto,
  }) async {
    // Resolve target payment id and base record.
    final ref = _resolvePembayaranRef(first, id);
    final resolvedId = ref.id;
    Pembayaran? base = ref.record;
    if (resolvedId == null) {
      throw ArgumentError('id Pembayaran wajib diisi');
    }

    final perjanjian = await _repository.ambilPerjanjianAktif();
    final perjanjianId = perjanjian?.id;
    final all = perjanjianId == null
        ? <Pembayaran>[]
        : await _repository.ambilPembayaranUntukPerjanjian(perjanjianId);
    // If not found in active, search any? Repository only by perjanjian; try all payments of active.
    Pembayaran? found;
    for (final p in all) {
      if (p.id == resolvedId) {
        found = p;
        break;
      }
    }
    // Fallback: if not found in active perjanjian, maybe payment id belongs to inactive; search all perjanjian? not available.
    if (found == null) {
      // try all payments by scanning? no global list; throw.
      throw StateError('Pembayaran tidak ditemukan');
    }
    base ??= found;
    final targetPerjanjianId = found.perjanjianId;

    final tgl = _dateOnly(tanggalBayar ?? base.tanggalBayar);
    final newNominal = nominal ?? base.nominal;
    if (newNominal <= 0) {
      throw ArgumentError('Nominal pembayaran harus lebih dari 0');
    }

    final manual = alokasi;

    if (manual != null) {
      final kewajibanList = await _repository.ambilKewajibanUntukPerjanjian(
        targetPerjanjianId,
      );
      _validasiAlokasi(
        manual,
        newNominal,
        kewajibanList.map((k) => k.id).toSet(),
      );
    }

    List<Alokasi> newAlokasi;
    if (manual != null) {
      newAlokasi = manual;
    } else {
      newAlokasi = List<Alokasi>.from(base.alokasi);
      // Trim manual allocation entries if they exceed new nominal.
      var sum = newAlokasi.fold<int>(0, (s, a) => s + a.nominal);
      while (sum > newNominal && newAlokasi.isNotEmpty) {
        final last = newAlokasi.last;
        final sumOthers = sum - last.nominal;
        final allowed = newNominal - sumOthers;
        if (allowed > 0) {
          newAlokasi[newAlokasi.length - 1] = Alokasi(
            id: last.id,
            pembayaranId: resolvedId,
            kewajibanId: last.kewajibanId,
            nominal: allowed,
          );
          sum = newNominal;
        } else {
          newAlokasi.removeLast();
          sum = sumOthers;
        }
      }
    }

    // Normalize alokasi to payment id.
    final fixedAlokasi = <Alokasi>[];
    for (var i = 0; i < newAlokasi.length; i++) {
      final a = newAlokasi[i];
      fixedAlokasi.add(
        Alokasi(
          id: a.id.isEmpty ? '${resolvedId}_a$i' : a.id,
          pembayaranId: resolvedId,
          kewajibanId: a.kewajibanId,
          nominal: a.nominal,
        ),
      );
    }

    final catatanResolved = catatan ?? base.catatan;
    final buktiResolved = buktiFoto ?? base.buktiFoto;

    final updated = Pembayaran(
      id: resolvedId,
      perjanjianId: base.perjanjianId,
      tanggalBayar: tgl,
      nominal: newNominal,
      catatan: catatanResolved,
      buktiFoto: buktiResolved,
      alokasi: fixedAlokasi,
    );

    await _repository.simpanPembayaran(updated);
    await _sinkronkanKewajiban(targetPerjanjianId);
    await sinkronkanPengingat();
    return updated;
  }

  Future<void> _hapusPembayaranImpl({Object? first, Object? id}) async {
    final ref = _resolvePembayaranRef(first, id);
    final resolvedId = ref.id;
    String? targetPerjanjianId = ref.record?.perjanjianId;
    if (resolvedId == null) {
      throw ArgumentError('id Pembayaran wajib diisi');
    }

    // Try to find perjanjianId from active payments if not provided.
    if (targetPerjanjianId == null) {
      final perjanjian = await _repository.ambilPerjanjianAktif();
      if (perjanjian != null) {
        final list = await _repository.ambilPembayaranUntukPerjanjian(
          perjanjian.id,
        );
        for (final p in list) {
          if (p.id == resolvedId) {
            targetPerjanjianId = p.perjanjianId;
            break;
          }
        }
      }
      targetPerjanjianId ??= (await _repository.ambilPerjanjianAktif())?.id;
    }

    await _repository.hapusPembayaran(resolvedId);
    if (targetPerjanjianId != null) {
      await _sinkronkanKewajiban(targetPerjanjianId);
    }
    await sinkronkanPengingat();
  }

  Future<Pembayaran> _alokasikanSisaImpl({Object? first, Object? id}) async {
    // Resolve payment.
    final ref = _resolvePembayaranRef(first, id);
    final resolvedId = ref.id;
    Pembayaran? base = ref.record;
    if (resolvedId == null) {
      throw ArgumentError('id Pembayaran wajib diisi');
    }

    final perjanjian = await _repository.ambilPerjanjianAktif();
    final perjanjianId = base?.perjanjianId ?? perjanjian?.id;
    if (perjanjianId == null) {
      throw StateError('Belum ada Perjanjian Sewa aktif');
    }
    final all = await _repository.ambilPembayaranUntukPerjanjian(perjanjianId);
    Pembayaran? found;
    for (final p in all) {
      if (p.id == resolvedId) {
        found = p;
        break;
      }
    }
    if (found == null) {
      throw StateError('Pembayaran tidak ditemukan');
    }
    base = found;

    var sisa = base.sisaBelumDialokasikan;
    if (sisa <= 0) {
      return base;
    }

    final aktifPeriode = await _repository.ambilPerjanjianAktif();
    if (aktifPeriode != null) {
      await _pastikanKewajibanTerbentuk(aktifPeriode, _clock.today());
    }

    final kewajibanList = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjianId,
    );
    final open =
        kewajibanList
            .where((k) => k.status != StatusKewajiban.lunas && k.sisa > 0)
            .toList()
          ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));

    final newAlokasi = List<Alokasi>.from(base.alokasi);

    // Allocate to existing open kewajiban.
    for (final k in open) {
      if (sisa <= 0) break;
      final remaining = k.sisa;
      if (remaining <= 0) continue;
      final alloc = remaining < sisa ? remaining : sisa;
      // Avoid duplicate allocation to same kewajiban? Append.
      newAlokasi.add(
        Alokasi(
          id: '${base.id}_a${k.nomorPeriode}_${newAlokasi.length}',
          pembayaranId: base.id,
          kewajibanId: k.id,
          nominal: alloc,
        ),
      );
      sisa -= alloc;
    }

    // Sisa hanya dibagikan ke Kewajiban yang sudah ada (SCR-22). Sisa yang
    // tidak muat tetap tersimpan di Pembayaran; tidak ada Periode baru dibuat.
    final updated = Pembayaran(
      id: base.id,
      perjanjianId: base.perjanjianId,
      tanggalBayar: base.tanggalBayar,
      nominal: base.nominal,
      catatan: base.catatan,
      buktiFoto: base.buktiFoto,
      alokasi: newAlokasi,
    );

    await _repository.simpanPembayaran(updated);
    await _sinkronkanKewajiban(perjanjianId);
    await sinkronkanPengingat();
    return updated;
  }

  ({String? id, Pembayaran? record}) _resolvePembayaranRef(
    Object? first,
    Object? id,
  ) {
    String? resolvedId;
    Pembayaran? record;
    if (first is Pembayaran) {
      record = first;
      resolvedId = first.id;
    } else if (first is String) {
      resolvedId = first;
    }
    if (id is Pembayaran) {
      record ??= id;
      resolvedId ??= id.id;
    } else if (id is String) {
      resolvedId ??= id;
    }
    return (id: resolvedId, record: record);
  }

  void _validasiAlokasi(
    List<Alokasi> alokasi,
    int nominal, [
    Set<String>? kewajibanIds,
  ]) {
    var total = 0;
    for (final a in alokasi) {
      if (a.nominal < 0) {
        throw ArgumentError('Nominal alokasi tidak boleh negatif');
      }
      if (kewajibanIds != null &&
          a.nominal > 0 &&
          !kewajibanIds.contains(a.kewajibanId)) {
        throw ArgumentError('Alokasi menunjuk Kewajiban yang tidak ada');
      }
      total += a.nominal;
    }
    if (total > nominal) {
      throw ArgumentError('Total alokasi melebihi nominal pembayaran');
    }
  }

  Future<Pembayaran> editPembayaran({
    Object? first,
    Object? id,
    DateTime? tanggalBayar,
    int? nominal,
    String? catatan,
    List<Alokasi>? alokasi,
    List<String>? buktiFoto,
  }) => _editPembayaranImpl(
    first: first,
    id: id,
    tanggalBayar: tanggalBayar,
    nominal: nominal,
    catatan: catatan,
    alokasi: alokasi,
    buktiFoto: buktiFoto,
  );

  Future<void> hapusPembayaran({Object? first, Object? id}) =>
      _hapusPembayaranImpl(first: first, id: id);

  Future<Pembayaran> alokasikanSisa({Object? first, Object? id}) =>
      _alokasikanSisaImpl(first: first, id: id);

  // ---------- Penyesuaian Kewajiban ----------

  Future<String> _newPenyesuaianId(
    DateTime tanggal, {
    String? perjanjianId,
  }) async {
    final existing = perjanjianId == null
        ? const <Penyesuaian>[]
        : await _repository.ambilPenyesuaianUntukPerjanjian(perjanjianId);
    return _nextId('adj_${_dateKey(tanggal)}_', existing.map((p) => p.id));
  }

  Future<Penyesuaian?> _cariPenyesuaian(String id) async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian != null) {
      final list = await _repository.ambilPenyesuaianUntukPerjanjian(
        perjanjian.id,
      );
      for (final p in list) {
        if (p.id == id) return p;
      }
    }
    return null;
  }

  Future<Penyesuaian> tambahPenyesuaian({
    String? kewajibanId,
    Kewajiban? kewajiban,
    required TipePenyesuaian tipe,
    required int nominal,
    required String alasan,
    DateTime? tanggalPenyesuaian,
    String? catatan,
    List<String>? buktiFoto,
    String? servisId,
  }) async {
    final resolvedKewajibanId = kewajiban?.id ?? kewajibanId;
    if (resolvedKewajibanId == null) {
      throw ArgumentError('kewajibanId Penyesuaian wajib diisi');
    }
    if (nominal <= 0) {
      throw ArgumentError('Nominal penyesuaian harus lebih dari 0');
    }
    final alasanResolved = _normalizeOptional(alasan);
    if (alasanResolved == null) {
      throw ArgumentError('Alasan penyesuaian wajib diisi');
    }

    final tanggal = _dateOnly(tanggalPenyesuaian ?? _clock.today());

    final perjanjian = await _repository.ambilPerjanjianAktif();
    String? perjanjianId;
    if (perjanjian != null) {
      final ks = await _repository.ambilKewajibanUntukPerjanjian(perjanjian.id);
      if (ks.any((k) => k.id == resolvedKewajibanId)) {
        perjanjianId = perjanjian.id;
      }
    }

    final item = Penyesuaian(
      id: await _newPenyesuaianId(tanggal, perjanjianId: perjanjianId),
      kewajibanId: resolvedKewajibanId,
      perjanjianId: perjanjianId,
      servisId: servisId,
      tipe: tipe,
      nominal: nominal,
      alasan: alasanResolved,
      tanggalPenyesuaian: tanggal,
      catatan: _normalizeOptional(catatan),
      buktiFoto: buktiFoto ?? const <String>[],
    );

    await _repository.simpanPenyesuaian(item);
    if (perjanjianId != null) {
      await _sinkronkanKewajiban(perjanjianId);
    }
    await sinkronkanPengingat();
    return item;
  }

  Future<Penyesuaian> editPenyesuaian({
    String? id,
    Penyesuaian? penyesuaian,
    String? kewajibanId,
    Kewajiban? kewajiban,
    TipePenyesuaian? tipe,
    int? nominal,
    String? alasan,
    DateTime? tanggalPenyesuaian,
    String? catatan,
    List<String>? buktiFoto,
  }) async {
    final resolvedId = penyesuaian?.id ?? id;
    if (resolvedId == null) {
      throw ArgumentError('id Penyesuaian wajib diisi');
    }
    Penyesuaian? base = penyesuaian ?? await _cariPenyesuaian(resolvedId);
    if (base == null) {
      throw StateError('Penyesuaian tidak ditemukan');
    }

    final targetKewajibanId = kewajiban?.id ?? kewajibanId ?? base.kewajibanId;
    final tipeResolved = tipe ?? base.tipe;
    final nominalResolved = nominal ?? base.nominal;
    if (nominalResolved <= 0) {
      throw ArgumentError('Nominal penyesuaian harus lebih dari 0');
    }
    final alasanResolved = _normalizeOptional(alasan ?? base.alasan);
    if (alasanResolved == null) {
      throw ArgumentError('Alasan penyesuaian wajib diisi');
    }
    final tanggal = _dateOnly(tanggalPenyesuaian ?? base.tanggalPenyesuaian);

    final perjanjian = await _repository.ambilPerjanjianAktif();
    String? perjanjianId = base.perjanjianId;
    if (perjanjian != null &&
        perjanjianId == null &&
        (await _repository.ambilKewajibanUntukPerjanjian(perjanjian.id))
            .any((k) => k.id == targetKewajibanId)) {
      perjanjianId = perjanjian.id;
    }

    final updated = Penyesuaian(
      id: resolvedId,
      kewajibanId: targetKewajibanId,
      perjanjianId: perjanjianId,
      servisId: base.servisId,
      tipe: tipeResolved,
      nominal: nominalResolved,
      alasan: alasanResolved,
      tanggalPenyesuaian: tanggal,
      catatan: catatan == null ? base.catatan : _normalizeOptional(catatan),
      buktiFoto: buktiFoto ?? base.buktiFoto,
    );

    await _repository.simpanPenyesuaian(updated);
    final syncId = perjanjianId ?? perjanjian?.id;
    if (syncId != null) {
      await _sinkronkanKewajiban(syncId);
    }
    await sinkronkanPengingat();
    return updated;
  }

  Future<void> hapusPenyesuaian(String id) async {
    final base = await _cariPenyesuaian(id);
    await _repository.hapusPenyesuaian(id);
    String? syncId = base?.perjanjianId;
    if (syncId == null) {
      final perjanjian = await _repository.ambilPerjanjianAktif();
      syncId = perjanjian?.id;
    }
    if (syncId != null) {
      await _sinkronkanKewajiban(syncId);
    }
    await sinkronkanPengingat();
  }

  Future<Penyesuaian> simpanPenyesuaian({
    String? id,
    Penyesuaian? penyesuaian,
    String? kewajibanId,
    Kewajiban? kewajiban,
    TipePenyesuaian? tipe,
    int? nominal,
    String? alasan,
    DateTime? tanggalPenyesuaian,
    String? catatan,
    List<String>? buktiFoto,
  }) {
    final resolvedId = penyesuaian?.id ?? id;
    if (resolvedId != null) {
      return editPenyesuaian(
        id: resolvedId,
        penyesuaian: penyesuaian,
        kewajibanId: kewajibanId,
        kewajiban: kewajiban,
        tipe: tipe,
        nominal: nominal,
        alasan: alasan,
        tanggalPenyesuaian: tanggalPenyesuaian,
        catatan: catatan,
        buktiFoto: buktiFoto,
      );
    }
    if (kewajibanId == null && kewajiban == null) {
      throw ArgumentError('kewajibanId Penyesuaian wajib diisi');
    }
    return tambahPenyesuaian(
      kewajibanId: kewajibanId,
      kewajiban: kewajiban,
      tipe: tipe ?? TipePenyesuaian.potongan,
      nominal: nominal ?? 0,
      alasan: alasan ?? '',
      tanggalPenyesuaian: tanggalPenyesuaian,
      catatan: catatan,
      buktiFoto: buktiFoto,
    );
  }

  Future<List<Penyesuaian>> ambilPenyesuaian({
    String? kewajibanId,
    Kewajiban? kewajiban,
    String? perjanjianId,
  }) async {
    final resolvedKewajibanId = kewajiban?.id ?? kewajibanId;
    if (resolvedKewajibanId != null) {
      return _repository.ambilPenyesuaianUntukKewajiban(resolvedKewajibanId);
    }
    final pid = perjanjianId ?? (await _repository.ambilPerjanjianAktif())?.id;
    if (pid == null) return <Penyesuaian>[];
    return _repository.ambilPenyesuaianUntukPerjanjian(pid);
  }

  Future<Pembayaran> simpanPembayaran({
    Object? first,
    Object? id,
    DateTime? tanggalBayar,
    int? nominal,
    String? catatan,
    List<Alokasi>? alokasi,
    List<String>? buktiFoto,
  }) {
    final hasId = first != null || id != null;
    if (hasId) {
      return editPembayaran(
        first: first,
        id: id,
        tanggalBayar: tanggalBayar,
        nominal: nominal,
        catatan: catatan,
        alokasi: alokasi,
        buktiFoto: buktiFoto,
      );
    }
    return catatPembayaran(
      tanggalBayar: tanggalBayar,
      nominal: nominal,
      catatan: catatan,
      alokasi: alokasi,
      buktiFoto: buktiFoto,
    );
  }

  // ---------- Servis ----------

  /// Id Servis unik dari data tersimpan, bukan counter per proses: setelah
  /// restart, Servis baru pada tanggal yang sama tidak boleh menimpa yang lama.
  Future<String> _newServisId(DateTime tanggal) async {
    final existing = await _repository.ambilCatatanServis();
    return _nextId('svc_${_dateKey(tanggal)}_', existing.map((s) => s.id));
  }

  ({String? id, CatatanServis? record}) _resolveCatatanServisRef(
    Object? first,
    Object? id,
  ) {
    String? resolvedId;
    CatatanServis? record;
    if (first is CatatanServis) {
      record = first;
      resolvedId = first.id;
    } else if (first is String) {
      resolvedId = first;
    }
    if (id is CatatanServis) {
      record ??= id;
      resolvedId ??= id.id;
    } else if (id is String) {
      resolvedId ??= id;
    }
    return (id: resolvedId, record: record);
  }

  Future<CatatanServis?> _cariCatatanServis(
    String id, {
    CatatanServis? known,
  }) async {
    if (known != null) return known;
    final list = await _repository.ambilCatatanServis();
    for (final c in list) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<List<Penyesuaian>> _penyesuaianUntukServis(String servisId) async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) return <Penyesuaian>[];
    final list = await _repository.ambilPenyesuaianUntukPerjanjian(
      perjanjian.id,
    );
    return list.where((p) => p.servisId == servisId).toList();
  }

  /// Join Servis → Penyesuaian → Tagihan untuk layar Servis
  /// (SCR-33, SCR-37, SCR-40) dalam satu implementasi.
  Future<Map<String, ({Penyesuaian penyesuaian, Kewajiban? kewajiban})>>
  ambilTautanServis() async {
    final kewajiban = await _ambilKewajibanImpl();
    final penyesuaian = await ambilPenyesuaian();
    final kewajibanById = {for (final k in kewajiban) k.id: k};
    final hasil = <String, ({Penyesuaian penyesuaian, Kewajiban? kewajiban})>{};
    for (final p in penyesuaian) {
      final servisId = p.servisId;
      if (servisId == null) continue;
      hasil[servisId] = (
        penyesuaian: p,
        kewajiban: kewajibanById[p.kewajibanId],
      );
    }
    return hasil;
  }

  Future<List<CatatanServis>> ambilRiwayatServis() async {
    final list = await _repository.ambilCatatanServis();
    list.sort((a, b) => b.tanggalServis.compareTo(a.tanggalServis));
    return list;
  }

  Future<CatatanServis> tambahCatatanServis({
    required DateTime tanggalServis,
    required String jenis,
    required int biaya,
    String? keterangan,
    List<String>? buktiFoto,
    String? kewajibanId,
    Kewajiban? kewajiban,
  }) async {
    final jenisResolved = _normalizeOptional(jenis);
    if (jenisResolved == null) {
      throw ArgumentError('Jenis servis wajib diisi');
    }
    if (biaya <= 0) {
      throw ArgumentError('Biaya servis harus lebih dari 0');
    }

    final tanggal = _dateOnly(tanggalServis);
    final catatan = CatatanServis(
      id: await _newServisId(tanggal),
      tanggalServis: tanggal,
      jenis: jenisResolved,
      biaya: biaya,
      keterangan: _normalizeOptional(keterangan),
      buktiFoto: buktiFoto ?? const <String>[],
    );
    await _repository.simpanCatatanServis(catatan);

    final targetKewajibanId = kewajiban?.id ?? kewajibanId;
    if (targetKewajibanId != null) {
      await tambahPenyesuaian(
        kewajibanId: targetKewajibanId,
        tipe: TipePenyesuaian.biayaTambahan,
        nominal: catatan.biaya,
        alasan: 'Servis: ${catatan.jenis}',
        tanggalPenyesuaian: catatan.tanggalServis,
        servisId: catatan.id,
      );
    }
    return catatan;
  }

  Future<CatatanServis> editCatatanServis({
    Object? first,
    Object? id,
    DateTime? tanggalServis,
    String? jenis,
    int? biaya,
    String? keterangan,
    List<String>? buktiFoto,
  }) async {
    final ref = _resolveCatatanServisRef(first, id);
    final resolvedId = ref.id;
    if (resolvedId == null) {
      throw ArgumentError('id Catatan Servis wajib diisi');
    }
    final base = await _cariCatatanServis(resolvedId, known: ref.record);
    if (base == null) {
      throw StateError('Catatan Servis tidak ditemukan');
    }

    final jenisResolved = _normalizeOptional(jenis ?? base.jenis);
    if (jenisResolved == null) {
      throw ArgumentError('Jenis servis wajib diisi');
    }
    final biayaResolved = biaya ?? base.biaya;
    if (biayaResolved <= 0) {
      throw ArgumentError('Biaya servis harus lebih dari 0');
    }

    final updated = CatatanServis(
      id: base.id,
      tanggalServis: _dateOnly(tanggalServis ?? base.tanggalServis),
      jenis: jenisResolved,
      biaya: biayaResolved,
      keterangan: keterangan == null
          ? base.keterangan
          : _normalizeOptional(keterangan),
      buktiFoto: buktiFoto ?? base.buktiFoto,
    );
    await _repository.simpanCatatanServis(updated);

    for (final p in await _penyesuaianUntukServis(updated.id)) {
      await editPenyesuaian(
        id: p.id,
        nominal: updated.biaya,
        tanggalPenyesuaian: updated.tanggalServis,
        alasan: 'Servis: ${updated.jenis}',
      );
    }
    return updated;
  }

  Future<void> hapusCatatanServis({Object? first, Object? id}) async {
    final ref = _resolveCatatanServisRef(first, id);
    final resolvedId = ref.id;
    if (resolvedId == null) {
      throw ArgumentError('id Catatan Servis wajib diisi');
    }

    final perjanjian = await _repository.ambilPerjanjianAktif();
    for (final p in await _penyesuaianUntukServis(resolvedId)) {
      await _repository.hapusPenyesuaian(p.id);
    }
    await _repository.hapusCatatanServis(resolvedId);

    if (perjanjian != null) {
      await _sinkronkanKewajiban(perjanjian.id);
    }
    await sinkronkanPengingat();
  }

  // ---------- Siklus hidup Perjanjian Sewa ----------

  Future<PerjanjianSewa> editPerjanjianSewa({
    String? namaPemberiSewa,
    String? identitasMobil,
    String? catatan,
  }) async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) {
      throw StateError('Belum ada Perjanjian Sewa');
    }
    final updated = PerjanjianSewa(
      id: perjanjian.id,
      tanggalMulai: perjanjian.tanggalMulai,
      tarifPerPeriode: perjanjian.tarifPerPeriode,
      namaPemberiSewa: _normalizeOptional(namaPemberiSewa),
      identitasMobil: _normalizeOptional(identitasMobil),
      catatan: _normalizeOptional(catatan),
      aktif: perjanjian.aktif,
      tanggalBerakhir: perjanjian.tanggalBerakhir,
      perubahanTarif: perjanjian.perubahanTarif,
    );
    await _repository.simpanPerjanjian(updated);
    await sinkronkanPengingat();
    return updated;
  }

  Future<PerjanjianSewa> nonaktifkanPerjanjianSewa({
    DateTime? tanggalBerakhir,
  }) async {
    if (tanggalBerakhir == null) {
      throw ArgumentError('tanggal berakhir Perjanjian Sewa wajib diisi');
    }
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) {
      throw StateError('Belum ada Perjanjian Sewa aktif');
    }
    final berakhir = _dateOnly(tanggalBerakhir);
    final mulai = _dateOnly(perjanjian.tanggalMulai);
    if (berakhir.isBefore(mulai)) {
      throw ArgumentError('Tanggal berakhir tidak boleh sebelum tanggal mulai');
    }
    if (berakhir.isAfter(_dateOnly(_clock.today()))) {
      throw ArgumentError('Tanggal berakhir tidak boleh setelah hari ini');
    }
    final updated = PerjanjianSewa(
      id: perjanjian.id,
      tanggalMulai: perjanjian.tanggalMulai,
      tarifPerPeriode: perjanjian.tarifPerPeriode,
      namaPemberiSewa: perjanjian.namaPemberiSewa,
      identitasMobil: perjanjian.identitasMobil,
      catatan: perjanjian.catatan,
      aktif: false,
      tanggalBerakhir: berakhir,
      perubahanTarif: perjanjian.perubahanTarif,
    );
    await _repository.simpanPerjanjian(updated);
    await _pastikanKewajibanTerbentuk(updated, _clock.today());
    await sinkronkanPengingat();
    return updated;
  }

  // ---------- Perubahan tarif ke depan ----------

  Future<PerjanjianSewa> ubahTarif({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
  }) async {
    final tarifResolved = tarifBaru;
    if (tarifResolved == null || tarifResolved <= 0) {
      throw ArgumentError('Tarif per periode harus lebih dari 0');
    }
    if (tanggalBerlaku == null) {
      throw ArgumentError('tanggal berlaku tarif wajib diisi');
    }
    final date = tanggalBerlaku;
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) {
      throw StateError('Belum ada Perjanjian Sewa aktif');
    }
    final effective = _dateOnly(date);
    if (effective.isBefore(_dateOnly(perjanjian.tanggalMulai))) {
      throw ArgumentError('Tanggal berlaku tidak boleh sebelum tanggal mulai');
    }

    final schedule = perjanjian.perubahanTarif.isEmpty
        ? <PerubahanTarif>[
            PerubahanTarif(
              tanggalBerlaku: _dateOnly(perjanjian.tanggalMulai),
              tarifPerPeriode: perjanjian.tarifPerPeriode,
            ),
          ]
        : List<PerubahanTarif>.from(perjanjian.perubahanTarif);
    schedule.add(
      PerubahanTarif(tanggalBerlaku: effective, tarifPerPeriode: tarifResolved),
    );

    final updated = PerjanjianSewa(
      id: perjanjian.id,
      tanggalMulai: perjanjian.tanggalMulai,
      tarifPerPeriode: tarifResolved,
      namaPemberiSewa: perjanjian.namaPemberiSewa,
      identitasMobil: perjanjian.identitasMobil,
      catatan: perjanjian.catatan,
      aktif: perjanjian.aktif,
      tanggalBerakhir: perjanjian.tanggalBerakhir,
      perubahanTarif: schedule,
    );
    await _repository.simpanPerjanjian(updated);

    final existing = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjian.id,
    );
    final updatedKs = <Kewajiban>[];
    for (final k in existing) {
      if (!_dateOnly(k.periodeMulai).isBefore(effective)) {
        final totalPenyesuaian = k.totalPenyesuaian;
        final totalJatuhTempo = tarifResolved + totalPenyesuaian;
        final alloc = k.totalDialokasikan;
        final sisaRaw = totalJatuhTempo - alloc;
        final sisa = sisaRaw < 0 ? 0 : sisaRaw;
        final StatusKewajiban status;
        if (totalJatuhTempo <= 0) {
          status = StatusKewajiban.lunas;
        } else if (alloc <= 0) {
          status = StatusKewajiban.belumBayar;
        } else if (alloc >= totalJatuhTempo) {
          status = StatusKewajiban.lunas;
        } else {
          status = StatusKewajiban.sebagian;
        }
        updatedKs.add(
          Kewajiban(
            id: k.id,
            perjanjianId: k.perjanjianId,
            nomorPeriode: k.nomorPeriode,
            periodeMulai: k.periodeMulai,
            periodeSelesai: k.periodeSelesai,
            jatuhTempo: k.jatuhTempo,
            nominalPokok: tarifResolved,
            totalPenyesuaian: totalPenyesuaian,
            totalJatuhTempo: totalJatuhTempo,
            totalDialokasikan: alloc,
            sisa: sisa,
            status: status,
          ),
        );
      } else {
        updatedKs.add(k);
      }
    }
    if (updatedKs.isNotEmpty) {
      await _repository.simpanKewajiban(updatedKs);
    }

    await _pastikanKewajibanTerbentuk(updated, _clock.today());
    await sinkronkanPengingat();
    return updated;
  }

  Future<List<Kewajiban>> _ambilKewajibanImpl({String? perjanjianId}) async {
    final targetId =
        perjanjianId ?? (await _repository.ambilPerjanjianAktif())?.id;
    if (targetId == null) return <Kewajiban>[];

    final aktif = await _repository.ambilPerjanjianAktif();
    if (aktif != null && aktif.id == targetId) {
      await _pastikanKewajibanTerbentuk(aktif, _clock.today());
    }

    final list = await _repository.ambilKewajibanUntukPerjanjian(targetId);
    list.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
    return list;
  }

  Future<List<Kewajiban>> ambilKewajiban({String? perjanjianId}) {
    return _ambilKewajibanImpl(perjanjianId: perjanjianId);
  }

  Future<List<Pembayaran>> _ambilRiwayatImpl({String? perjanjianId}) async {
    final targetId =
        perjanjianId ?? (await _repository.ambilPerjanjianAktif())?.id;
    if (targetId == null) return <Pembayaran>[];
    final list = await _repository.ambilPembayaranUntukPerjanjian(targetId);
    list.sort((a, b) => b.tanggalBayar.compareTo(a.tanggalBayar));
    return list;
  }

  Future<List<Pembayaran>> ambilRiwayatPembayaran({String? perjanjianId}) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }

  Future<List<Pembayaran>> ambilPembayaran({String? perjanjianId}) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }

  // ---------- Pengingat notifikasi lokal ----------

  /// Id Kewajiban dari notifikasi pengingat yang diketuk pengguna.
  Stream<String> get ketukanPengingat =>
      _scheduler?.ketukanPengingat ?? const Stream.empty();

  Future<PengaturanPengingat> aturPengingat({
    bool? aktif,
    int? jam,
    int? menit,
  }) async {
    final existing = await _repository.ambilPengaturanPengingat();
    final jamResolved = jam ?? existing?.jam ?? PengaturanPengingat.jamDefault;
    final menitResolved =
        menit ?? existing?.menit ?? PengaturanPengingat.menitDefault;
    if (jamResolved < 0 || jamResolved > 23) {
      throw ArgumentError('Jam pengingat harus 0-23');
    }
    if (menitResolved < 0 || menitResolved > 59) {
      throw ArgumentError('Menit pengingat harus 0-59');
    }
    final aktifResolved = aktif ?? existing?.aktif ?? true;
    final pengaturan = PengaturanPengingat(
      aktif: aktifResolved,
      jam: jamResolved,
      menit: menitResolved,
    );
    await _repository.simpanPengaturanPengingat(pengaturan);
    await sinkronkanPengingat();
    return pengaturan;
  }

  Future<PengaturanPengingat?> ambilPengaturanPengingat() async {
    return _repository.ambilPengaturanPengingat();
  }

  Future<bool> eligibilitasPengingat(
    Kewajiban kewajiban,
    DateTime waktu,
  ) async {
    final pengaturan = await _repository.ambilPengaturanPengingat();
    final aktif = pengaturan?.aktif ?? true;
    if (!aktif) return false;
    if (kewajiban.status == StatusKewajiban.lunas) return false;
    final hari = DateTime(waktu.year, waktu.month, waktu.day);
    final jatuhTempo = DateTime(
      kewajiban.jatuhTempo.year,
      kewajiban.jatuhTempo.month,
      kewajiban.jatuhTempo.day,
    );
    return !jatuhTempo.isBefore(hari);
  }

  // ---------- Sinkronisasi pengingat ----------
  Future<void> sinkronkanPengingat() async {
    final scheduler = _scheduler;
    if (scheduler == null) return;

    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) return;

    await _pastikanKewajibanTerbentuk(perjanjian, _clock.today());

    final kewajibanList = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjian.id,
    );

    // SCR-58: Sewa nonaktif tidak punya pengingat. Batalkan jadwal yang ada
    // agar Tagihan yang jatuh tempo hari ini tidak tetap dijadwalkan.
    if (!perjanjian.aktif) {
      for (final k in kewajibanList) {
        await scheduler.batalkanPengingat(k.id);
      }
      return;
    }

    final pengaturan = await _repository.ambilPengaturanPengingat();
    final settings =
        pengaturan ??
        const PengaturanPengingat(
          aktif: true,
          jam: PengaturanPengingat.jamDefault,
          menit: PengaturanPengingat.menitDefault,
        );

    final today = _clock.today();
    for (final k in kewajibanList) {
      final eligible =
          settings.aktif &&
          k.status != StatusKewajiban.lunas &&
          !_dateOnly(k.jatuhTempo).isBefore(_dateOnly(today));
      if (eligible) {
        await scheduler.jadwalkanPengingat(kewajiban: k, pengaturan: settings);
      } else {
        await scheduler.batalkanPengingat(k.id);
      }
    }

    // Proyeksi satu periode berikutnya (tidak disimpan) agar pengingat
    // jatuh tempo berikutnya ada sebelum periode dibuat.
    if (perjanjian.aktif) {
      final maxNomor = kewajibanList.isEmpty
          ? 0
          : kewajibanList
                .map((k) => k.nomorPeriode)
                .reduce((a, b) => a > b ? a : b);
      final nextNomor = maxNomor + 1;
      var mulai = _dateOnly(perjanjian.tanggalMulai);
      for (var i = 1; i < nextNomor; i++) {
        mulai = mulai.add(const Duration(days: panjangPeriodeHari));
      }
      final selesai = mulai.add(const Duration(days: panjangPeriodeHari - 1));
      final next = _buatKewajibanAwal(
        perjanjian: perjanjian,
        nomorPeriode: nextNomor,
        periodeMulai: mulai,
        periodeSelesai: selesai,
      );
      final eligible =
          settings.aktif &&
          next.status != StatusKewajiban.lunas &&
          !_dateOnly(next.jatuhTempo).isBefore(_dateOnly(today));
      if (eligible) {
        await scheduler.jadwalkanPengingat(
          kewajiban: next,
          pengaturan: settings,
        );
      }
    }
  }

  // Aliases for compatibility with possible caller names.
  Future<void> sinkronisasiPengingat() => sinkronkanPengingat();
  Future<void> sinkronkanSemuaPengingat() => sinkronkanPengingat();
  Future<void> sinkronisasiSemuaPengingat() => sinkronkanPengingat();
  Future<void> sinkronkanPengingatSemua() => sinkronkanPengingat();
  Future<void> sinkronisasiPengingatSemua() => sinkronkanPengingat();
  Future<void> sinkronkanJadwalPengingat() => sinkronkanPengingat();
  Future<void> sinkronisasiJadwalPengingat() => sinkronkanPengingat();
  Future<void> syncPengingat() => sinkronkanPengingat();
  Future<void> resyncPengingat() => sinkronkanPengingat();
  Future<void> syncReminders() => sinkronkanPengingat();
  Future<void> resyncReminders() => sinkronkanPengingat();
  Future<void> syncReminder() => sinkronkanPengingat();
  Future<void> synchronizePengingat() => sinkronkanPengingat();
  Future<void> synchronizeReminders() => sinkronkanPengingat();

  // ---------- Backup / restore (replace-all) ----------

  Future<BackupData> eksporBackup() async {
    final backup = await _repository.ambilBackup();
    if (backup.dieksporPada == null) {
      final now = _clock.today();
      backup['dieksporPada'] =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
    backup['versi'] = BackupData.versiTerbaru;
    return backup;
  }

  void validasiBackup(BackupData backup) {
    try {
      final _ = backup.perjanjianAktif;
    } catch (_) {
      throw const FormatException('Bagian perjanjian aktif tidak valid.');
    }
    try {
      final _ = backup.kewajiban;
    } catch (_) {
      throw const FormatException('Bagian kewajiban tidak valid.');
    }
    try {
      final _ = backup.pembayaran;
    } catch (_) {
      throw const FormatException('Bagian pembayaran tidak valid.');
    }
    try {
      final _ = backup.penyesuaian;
    } catch (_) {
      throw const FormatException('Bagian penyesuaian tidak valid.');
    }
    try {
      final _ = backup.catatanServis;
    } catch (_) {
      throw const FormatException('Bagian catatan servis tidak valid.');
    }
    try {
      final _ = backup.pengaturanPengingat;
    } catch (_) {
      throw const FormatException('Bagian pengaturan pengingat tidak valid.');
    }

    final perjanjian = backup.perjanjianAktif;
    if (perjanjian == null) return;

    final kewajibanIds = backup.kewajiban.map((k) => k.id).toSet();
    for (final k in backup.kewajiban) {
      if (k.perjanjianId != perjanjian.id) {
        throw const FormatException('Bagian kewajiban tidak valid.');
      }
    }
    for (final p in backup.pembayaran) {
      if (p.perjanjianId != perjanjian.id) {
        throw const FormatException('Bagian pembayaran tidak valid.');
      }
      for (final a in p.alokasi) {
        if (!kewajibanIds.contains(a.kewajibanId)) {
          throw const FormatException('Bagian pembayaran tidak valid.');
        }
      }
    }
    for (final a in backup.penyesuaian) {
      if (!kewajibanIds.contains(a.kewajibanId)) {
        throw const FormatException('Bagian penyesuaian tidak valid.');
      }
    }
  }

  Future<void> imporBackup(BackupData backup) async {
    validasiBackup(backup);
    final payload = backup.migrasikan();
    await _repository.gantiSemuaData(payload);
    final perjanjian = payload.perjanjianAktif;
    if (perjanjian != null) {
      await _sinkronkanKewajiban(perjanjian.id);
    }
    try {
      await sinkronkanPengingat();
    } catch (_) {
      // best-effort
    }
  }
}
