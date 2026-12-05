import '../models/dashboard_state.dart';
import '../models/kewajiban.dart';
import '../models/pembayaran.dart';
import '../models/penyesuaian.dart';
import '../models/perjanjian_sewa.dart';
import '../repositories/kassewa_repository.dart';
import 'clock.dart';

class KasSewaService {
  KasSewaService({required KasSewaRepository repository, required Clock clock})
    : _repository = repository,
      _clock = clock;

  final KasSewaRepository _repository;
  final Clock _clock;

  static const int tarifDefaultPerPeriode = 600000;
  static const int panjangPeriodeHari = 7;

  Future<DashboardState> lihatDashboard() async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null || !perjanjian.aktif) {
      return const DashboardButuhSetup();
    }

    final hariIni = _clock.today();
    final semuaKewajiban = await _pastikanKewajibanTerbentuk(
      perjanjian,
      hariIni,
    );

    final periodeBerjalan = _periodeBerjalan(semuaKewajiban, hariIni);
    final totalTunggakan = _hitungTotalTunggakan(semuaKewajiban, hariIni);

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
      final end = _dateOnly(perjanjian.tanggalBerakhir!);
      if (end.isBefore(batas)) batas = end;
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
        if (chosen == null || rb.isAfter(_dateOnly(chosen.tanggalBerlaku))) {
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

    final updated = <Kewajiban>[];
    for (final k in kewajibanList) {
      final penyesuaianList = await _repository.ambilPenyesuaianUntukKewajiban(
        k.id,
      );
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
      updated.add(
        Kewajiban(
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
        ),
      );
    }

    if (updated.isNotEmpty) {
      await _repository.simpanKewajiban(updated);
    }
  }

  static int _paymentCounter = 0;
  String _newPaymentId(DateTime tanggal) {
    _paymentCounter += 1;
    return 'pay_${_dateKey(tanggal)}_$_paymentCounter';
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
      _validasiAlokasi(manual, jumlahResolved);
    }

    final id = _newPaymentId(tgl);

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

    await _pastikanPeriodeUntukAlokasi(perjanjian.id, fixedAlokasi);
    await _repository.simpanPembayaran(pembayaran);
    await _sinkronkanKewajiban(perjanjian.id);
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
      _validasiAlokasi(manual, newNominal);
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

    await _pastikanPeriodeUntukAlokasi(targetPerjanjianId, fixedAlokasi);
    await _repository.simpanPembayaran(updated);
    await _sinkronkanKewajiban(targetPerjanjianId);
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

    // If still sisa, create next periods and allocate, capped by each period's due.
    if (sisa > 0 && perjanjian != null) {
      var lastNomor = kewajibanList.isEmpty
          ? 0
          : kewajibanList
                .map((k) => k.nomorPeriode)
                .reduce((a, b) => a > b ? a : b);
      var attempts = 0;
      while (sisa > 0 && attempts < 10) {
        attempts += 1;
        lastNomor += 1;
        await _buatKewajibanSampai(perjanjian, lastNomor);
        final refreshed = await _repository.ambilKewajibanUntukPerjanjian(
          perjanjianId,
        );
        final next = refreshed
            .where((k) => k.nomorPeriode == lastNomor)
            .toList();
        if (next.isEmpty) break;
        final k = next.first;
        final alloc = k.sisa > 0 && k.sisa < sisa ? k.sisa : sisa;
        if (alloc <= 0) break;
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
    }

    await _pastikanPeriodeUntukAlokasi(perjanjianId, newAlokasi);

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

  void _validasiAlokasi(List<Alokasi> alokasi, int nominal) {
    var total = 0;
    for (final a in alokasi) {
      if (a.nominal < 0) {
        throw ArgumentError('Nominal alokasi tidak boleh negatif');
      }
      total += a.nominal;
    }
    if (total > nominal) {
      throw ArgumentError('Total alokasi melebihi nominal pembayaran');
    }
  }

  Future<void> _pastikanPeriodeUntukAlokasi(
    String perjanjianId,
    List<Alokasi> alokasi,
  ) async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null || perjanjian.id != perjanjianId) return;
    var maxNomor = 0;
    final prefix = '${perjanjianId}_p';
    for (final a in alokasi) {
      if (a.nominal <= 0) continue;
      final id = a.kewajibanId;
      if (id.startsWith(prefix)) {
        final n = int.tryParse(id.substring(prefix.length));
        if (n != null && n > maxNomor) maxNomor = n;
      }
    }
    if (maxNomor > 0) {
      await _buatKewajibanSampai(perjanjian, maxNomor);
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

  static int _penyesuaianCounter = 0;
  String _newPenyesuaianId(DateTime tanggal) {
    _penyesuaianCounter += 1;
    return 'adj_${_dateKey(tanggal)}_$_penyesuaianCounter';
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
      id: _newPenyesuaianId(tanggal),
      kewajibanId: resolvedKewajibanId,
      perjanjianId: perjanjianId,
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

  // ---------- Siklus hidup Perjanjian Sewa ----------

  Future<PerjanjianSewa> nonaktifkanPerjanjianSewa({
    DateTime? tanggalBerakhir,
    DateTime? tanggalSelesai,
    DateTime? endDate,
    DateTime? end,
    DateTime? tanggal,
    DateTime? tanggalBerakhirPerjanjian,
    DateTime? tanggalSelesaiPerjanjian,
  }) async {
    final date =
        tanggalBerakhir ??
        tanggalSelesai ??
        endDate ??
        end ??
        tanggalBerakhirPerjanjian ??
        tanggalSelesaiPerjanjian;
    if (date == null) {
      throw ArgumentError('tanggal berakhir Perjanjian Sewa wajib diisi');
    }
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) {
      throw StateError('Belum ada Perjanjian Sewa aktif');
    }
    final updated = PerjanjianSewa(
      id: perjanjian.id,
      tanggalMulai: perjanjian.tanggalMulai,
      tarifPerPeriode: perjanjian.tarifPerPeriode,
      namaPemberiSewa: perjanjian.namaPemberiSewa,
      identitasMobil: perjanjian.identitasMobil,
      catatan: perjanjian.catatan,
      aktif: false,
      tanggalBerakhir: _dateOnly(date),
      perubahanTarif: perjanjian.perubahanTarif,
    );
    await _repository.simpanPerjanjian(updated);
    await _pastikanKewajibanTerbentuk(updated, _clock.today());
    return updated;
  }

  Future<PerjanjianSewa> nonaktifkanPerjanjian({
    DateTime? tanggalBerakhir,
    DateTime? tanggalSelesai,
    DateTime? endDate,
    DateTime? end,
    DateTime? tanggal,
    DateTime? tanggalBerakhirPerjanjian,
    DateTime? tanggalSelesaiPerjanjian,
  }) => nonaktifkanPerjanjianSewa(
    tanggalBerakhir: tanggalBerakhir,
    tanggalSelesai: tanggalSelesai,
    endDate: endDate,
    end: end,
    tanggalBerakhirPerjanjian: tanggalBerakhirPerjanjian,
    tanggalSelesaiPerjanjian: tanggalSelesaiPerjanjian,
  );

  Future<PerjanjianSewa> tandaiNonaktif({
    DateTime? tanggalBerakhir,
    DateTime? tanggalSelesai,
    DateTime? endDate,
    DateTime? end,
    DateTime? tanggal,
    DateTime? tanggalBerakhirPerjanjian,
    DateTime? tanggalSelesaiPerjanjian,
  }) => nonaktifkanPerjanjianSewa(
    tanggalBerakhir: tanggalBerakhir,
    tanggalSelesai: tanggalSelesai,
    endDate: endDate,
    end: end,
    tanggalBerakhirPerjanjian: tanggalBerakhirPerjanjian,
    tanggalSelesaiPerjanjian: tanggalSelesaiPerjanjian,
  );

  Future<PerjanjianSewa> akhiriPerjanjian({
    DateTime? tanggalBerakhir,
    DateTime? tanggalSelesai,
    DateTime? endDate,
    DateTime? end,
    DateTime? tanggal,
    DateTime? tanggalBerakhirPerjanjian,
    DateTime? tanggalSelesaiPerjanjian,
  }) => nonaktifkanPerjanjianSewa(
    tanggalBerakhir: tanggalBerakhir,
    tanggalSelesai: tanggalSelesai,
    endDate: endDate,
    end: end,
    tanggalBerakhirPerjanjian: tanggalBerakhirPerjanjian,
    tanggalSelesaiPerjanjian: tanggalSelesaiPerjanjian,
  );

  Future<PerjanjianSewa> akhiriPerjanjianSewa({
    DateTime? tanggalBerakhir,
    DateTime? tanggalSelesai,
    DateTime? endDate,
    DateTime? end,
    DateTime? tanggal,
    DateTime? tanggalBerakhirPerjanjian,
    DateTime? tanggalSelesaiPerjanjian,
  }) => nonaktifkanPerjanjianSewa(
    tanggalBerakhir: tanggalBerakhir,
    tanggalSelesai: tanggalSelesai,
    endDate: endDate,
    end: end,
    tanggalBerakhirPerjanjian: tanggalBerakhirPerjanjian,
    tanggalSelesaiPerjanjian: tanggalSelesaiPerjanjian,
  );

  // ---------- Perubahan tarif ke depan ----------

  Future<PerjanjianSewa> ubahTarif({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
    int? tarifPerPeriode,
    int? tarif,
    int? newRate,
    int? rate,
    int? value,
    int? nominal,
    DateTime? berlakuMulai,
    DateTime? tanggalEfektif,
    DateTime? effectiveDate,
    DateTime? tanggal,
    DateTime? mulaiBerlaku,
    DateTime? berlaku,
    DateTime? tanggalBerlakuTarif,
    DateTime? tanggalMulaiBerlaku,
    DateTime? tanggalBerlakuTarifBaru,
  }) async {
    final tarifResolved =
        tarifBaru ??
        tarifPerPeriode ??
        tarif ??
        newRate ??
        rate ??
        value ??
        nominal;
    if (tarifResolved == null || tarifResolved <= 0) {
      throw ArgumentError('Tarif per periode harus lebih dari 0');
    }
    final date =
        tanggalBerlaku ??
        berlakuMulai ??
        tanggalEfektif ??
        effectiveDate ??
        mulaiBerlaku ??
        berlaku ??
        tanggalBerlakuTarif ??
        tanggalMulaiBerlaku ??
        tanggalBerlakuTarifBaru ??
        _clock.today();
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

    // Update nominalPokok for periods starting on/after effective date.
    final existing = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjian.id,
    );
    final updatedKs = <Kewajiban>[];
    for (final k in existing) {
      if (!_dateOnly(k.periodeMulai).isBefore(effective)) {
        updatedKs.add(
          Kewajiban(
            id: k.id,
            perjanjianId: k.perjanjianId,
            nomorPeriode: k.nomorPeriode,
            periodeMulai: k.periodeMulai,
            periodeSelesai: k.periodeSelesai,
            jatuhTempo: k.jatuhTempo,
            nominalPokok: tarifResolved,
            totalPenyesuaian: k.totalPenyesuaian,
            totalJatuhTempo: k.totalJatuhTempo,
            totalDialokasikan: k.totalDialokasikan,
            sisa: k.sisa,
            status: k.status,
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
    return updated;
  }

  Future<PerjanjianSewa> ubahTarifPerjanjian({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
    int? tarifPerPeriode,
    int? tarif,
    int? newRate,
    int? rate,
    int? value,
    int? nominal,
    DateTime? berlakuMulai,
    DateTime? tanggalEfektif,
    DateTime? effectiveDate,
    DateTime? tanggal,
    DateTime? mulaiBerlaku,
    DateTime? berlaku,
    DateTime? tanggalBerlakuTarif,
    DateTime? tanggalMulaiBerlaku,
    DateTime? tanggalBerlakuTarifBaru,
  }) => ubahTarif(
    tarifBaru: tarifBaru,
    tanggalBerlaku: tanggalBerlaku,
    tarifPerPeriode: tarifPerPeriode,
    tarif: tarif,
    newRate: newRate,
    rate: rate,
    value: value,
    nominal: nominal,
    berlakuMulai: berlakuMulai,
    tanggalEfektif: tanggalEfektif,
    effectiveDate: effectiveDate,
    mulaiBerlaku: mulaiBerlaku,
    berlaku: berlaku,
    tanggalBerlakuTarif: tanggalBerlakuTarif,
    tanggalMulaiBerlaku: tanggalMulaiBerlaku,
    tanggalBerlakuTarifBaru: tanggalBerlakuTarifBaru,
  );

  Future<PerjanjianSewa> ubahTarifPerjanjianSewa({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
    int? tarifPerPeriode,
    int? tarif,
    int? newRate,
    int? rate,
    int? value,
    int? nominal,
    DateTime? berlakuMulai,
    DateTime? tanggalEfektif,
    DateTime? effectiveDate,
    DateTime? tanggal,
    DateTime? mulaiBerlaku,
    DateTime? berlaku,
    DateTime? tanggalBerlakuTarif,
    DateTime? tanggalMulaiBerlaku,
    DateTime? tanggalBerlakuTarifBaru,
  }) => ubahTarif(
    tarifBaru: tarifBaru,
    tanggalBerlaku: tanggalBerlaku,
    tarifPerPeriode: tarifPerPeriode,
    tarif: tarif,
    newRate: newRate,
    rate: rate,
    value: value,
    nominal: nominal,
    berlakuMulai: berlakuMulai,
    tanggalEfektif: tanggalEfektif,
    effectiveDate: effectiveDate,
    mulaiBerlaku: mulaiBerlaku,
    berlaku: berlaku,
    tanggalBerlakuTarif: tanggalBerlakuTarif,
    tanggalMulaiBerlaku: tanggalMulaiBerlaku,
    tanggalBerlakuTarifBaru: tanggalBerlakuTarifBaru,
  );

  Future<PerjanjianSewa> ubahTarifPerPeriode({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
    int? tarifPerPeriode,
    int? tarif,
    int? newRate,
    int? rate,
    int? value,
    int? nominal,
    DateTime? berlakuMulai,
    DateTime? tanggalEfektif,
    DateTime? effectiveDate,
    DateTime? tanggal,
    DateTime? mulaiBerlaku,
    DateTime? berlaku,
    DateTime? tanggalBerlakuTarif,
    DateTime? tanggalMulaiBerlaku,
    DateTime? tanggalBerlakuTarifBaru,
  }) => ubahTarif(
    tarifBaru: tarifBaru,
    tanggalBerlaku: tanggalBerlaku,
    tarifPerPeriode: tarifPerPeriode,
    tarif: tarif,
    newRate: newRate,
    rate: rate,
    value: value,
    nominal: nominal,
    berlakuMulai: berlakuMulai,
    tanggalEfektif: tanggalEfektif,
    effectiveDate: effectiveDate,
    mulaiBerlaku: mulaiBerlaku,
    berlaku: berlaku,
    tanggalBerlakuTarif: tanggalBerlakuTarif,
    tanggalMulaiBerlaku: tanggalMulaiBerlaku,
    tanggalBerlakuTarifBaru: tanggalBerlakuTarifBaru,
  );

  Future<PerjanjianSewa> aturTarifBaru({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
    int? tarifPerPeriode,
    int? tarif,
    int? newRate,
    int? rate,
    int? value,
    int? nominal,
    DateTime? berlakuMulai,
    DateTime? tanggalEfektif,
    DateTime? effectiveDate,
    DateTime? tanggal,
    DateTime? mulaiBerlaku,
    DateTime? berlaku,
    DateTime? tanggalBerlakuTarif,
    DateTime? tanggalMulaiBerlaku,
    DateTime? tanggalBerlakuTarifBaru,
  }) => ubahTarif(
    tarifBaru: tarifBaru,
    tanggalBerlaku: tanggalBerlaku,
    tarifPerPeriode: tarifPerPeriode,
    tarif: tarif,
    newRate: newRate,
    rate: rate,
    value: value,
    nominal: nominal,
    berlakuMulai: berlakuMulai,
    tanggalEfektif: tanggalEfektif,
    effectiveDate: effectiveDate,
    mulaiBerlaku: mulaiBerlaku,
    berlaku: berlaku,
    tanggalBerlakuTarif: tanggalBerlakuTarif,
    tanggalMulaiBerlaku: tanggalMulaiBerlaku,
    tanggalBerlakuTarifBaru: tanggalBerlakuTarifBaru,
  );

  Future<PerjanjianSewa> gantiTarif({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
    int? tarifPerPeriode,
    int? tarif,
    int? newRate,
    int? rate,
    int? value,
    int? nominal,
    DateTime? berlakuMulai,
    DateTime? tanggalEfektif,
    DateTime? effectiveDate,
    DateTime? tanggal,
    DateTime? mulaiBerlaku,
    DateTime? berlaku,
    DateTime? tanggalBerlakuTarif,
    DateTime? tanggalMulaiBerlaku,
    DateTime? tanggalBerlakuTarifBaru,
  }) => ubahTarif(
    tarifBaru: tarifBaru,
    tanggalBerlaku: tanggalBerlaku,
    tarifPerPeriode: tarifPerPeriode,
    tarif: tarif,
    newRate: newRate,
    rate: rate,
    value: value,
    nominal: nominal,
    berlakuMulai: berlakuMulai,
    tanggalEfektif: tanggalEfektif,
    effectiveDate: effectiveDate,
    mulaiBerlaku: mulaiBerlaku,
    berlaku: berlaku,
    tanggalBerlakuTarif: tanggalBerlakuTarif,
    tanggalMulaiBerlaku: tanggalMulaiBerlaku,
    tanggalBerlakuTarifBaru: tanggalBerlakuTarifBaru,
  );

  Future<PerjanjianSewa> setTarifBaru({
    int? tarifBaru,
    DateTime? tanggalBerlaku,
    int? tarifPerPeriode,
    int? tarif,
    int? newRate,
    int? rate,
    int? value,
    int? nominal,
    DateTime? berlakuMulai,
    DateTime? tanggalEfektif,
    DateTime? effectiveDate,
    DateTime? tanggal,
    DateTime? mulaiBerlaku,
    DateTime? berlaku,
    DateTime? tanggalBerlakuTarif,
    DateTime? tanggalMulaiBerlaku,
    DateTime? tanggalBerlakuTarifBaru,
  }) => ubahTarif(
    tarifBaru: tarifBaru,
    tanggalBerlaku: tanggalBerlaku,
    tarifPerPeriode: tarifPerPeriode,
    tarif: tarif,
    newRate: newRate,
    rate: rate,
    value: value,
    nominal: nominal,
    berlakuMulai: berlakuMulai,
    tanggalEfektif: tanggalEfektif,
    effectiveDate: effectiveDate,
    mulaiBerlaku: mulaiBerlaku,
    berlaku: berlaku,
    tanggalBerlakuTarif: tanggalBerlakuTarif,
    tanggalMulaiBerlaku: tanggalMulaiBerlaku,
    tanggalBerlakuTarifBaru: tanggalBerlakuTarifBaru,
  );

  Future<List<Kewajiban>> _ambilKewajibanImpl({String? perjanjianId}) async {
    final targetId =
        perjanjianId ?? (await _repository.ambilPerjanjianAktif())?.id;
    if (targetId == null) return <Kewajiban>[];

    final aktif = await _repository.ambilPerjanjianAktif();
    if (aktif != null && aktif.id == targetId && aktif.aktif) {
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
}
