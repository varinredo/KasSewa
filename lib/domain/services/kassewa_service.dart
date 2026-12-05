import '../models/dashboard_state.dart';
import '../models/kewajiban.dart';
import '../models/pembayaran.dart';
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
    if (perjanjian == null) {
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

    final perjanjian = PerjanjianSewa(
      id: 'ps_${_dateKey(_dateOnly(tanggalMulai))}',
      tanggalMulai: _dateOnly(tanggalMulai),
      tarifPerPeriode: tarifPerPeriode,
      namaPemberiSewa: _normalizeOptional(namaPemberiSewa),
      identitasMobil: _normalizeOptional(identitasMobil),
      catatan: _normalizeOptional(catatan),
      aktif: true,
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
    final batas = _dateOnly(hariIni);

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
    final nominal = perjanjian.tarifPerPeriode;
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

    final updated = kewajibanList.map((k) {
      final alloc = allocatedTotals[k.id] ?? 0;
      final sisaRaw = k.totalJatuhTempo - alloc;
      final sisa = sisaRaw < 0 ? 0 : sisaRaw;
      final StatusKewajiban status;
      if (k.totalJatuhTempo <= 0) {
        status = StatusKewajiban.lunas;
      } else if (alloc <= 0) {
        status = StatusKewajiban.belumBayar;
      } else if (alloc >= k.totalJatuhTempo) {
        status = StatusKewajiban.lunas;
      } else {
        status = StatusKewajiban.sebagian;
      }
      return Kewajiban(
        id: k.id,
        perjanjianId: k.perjanjianId,
        nomorPeriode: k.nomorPeriode,
        periodeMulai: k.periodeMulai,
        periodeSelesai: k.periodeSelesai,
        jatuhTempo: k.jatuhTempo,
        nominalPokok: k.nominalPokok,
        totalPenyesuaian: k.totalPenyesuaian,
        totalJatuhTempo: k.totalJatuhTempo,
        totalDialokasikan: alloc,
        sisa: sisa,
        status: status,
      );
    }).toList();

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
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) async {
    final perjanjian = await _repository.ambilPerjanjianAktif();
    if (perjanjian == null) {
      throw StateError('Belum ada Perjanjian Sewa aktif');
    }

    final tgl = _dateOnly(
      tanggalBayar ?? tanggal ?? tanggalPembayaran ?? _clock.today(),
    );
    final jumlahResolved =
        nominal ?? jumlah ?? nominalBayar ?? nominalPembayaran ?? jumlahBayar;
    if (jumlahResolved == null || jumlahResolved <= 0) {
      throw ArgumentError('Nominal pembayaran harus lebih dari 0');
    }

    await _pastikanKewajibanTerbentuk(perjanjian, _clock.today());

    final manual =
        alokasi ?? alokasis ?? daftarAlokasi ?? allocations ?? daftarAlokasis;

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
      alokasi: fixedAlokasi,
    );

    await _pastikanPeriodeUntukAlokasi(perjanjian.id, fixedAlokasi);
    await _repository.simpanPembayaran(pembayaran);
    await _sinkronkanKewajiban(perjanjian.id);
    return pembayaran;
  }

  Future<Pembayaran> catatPembayaran({
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) {
    return _catatPembayaranImpl(
      tanggalBayar: tanggalBayar,
      tanggal: tanggal,
      tanggalPembayaran: tanggalPembayaran,
      nominal: nominal,
      jumlah: jumlah,
      nominalBayar: nominalBayar,
      nominalPembayaran: nominalPembayaran,
      jumlahBayar: jumlahBayar,
      catatan: catatan,
      alokasi: alokasi,
      alokasis: alokasis,
      daftarAlokasi: daftarAlokasi,
      allocations: allocations,
      daftarAlokasis: daftarAlokasis,
    );
  }

  Future<Pembayaran> buatPembayaran({
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) {
    return catatPembayaran(
      tanggalBayar: tanggalBayar,
      tanggal: tanggal,
      tanggalPembayaran: tanggalPembayaran,
      nominal: nominal,
      jumlah: jumlah,
      nominalBayar: nominalBayar,
      nominalPembayaran: nominalPembayaran,
      jumlahBayar: jumlahBayar,
      catatan: catatan,
      alokasi: alokasi,
      alokasis: alokasis,
      daftarAlokasi: daftarAlokasi,
      allocations: allocations,
      daftarAlokasis: daftarAlokasis,
    );
  }

  Future<Pembayaran> simpanPembayaranService({
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) {
    return catatPembayaran(
      tanggalBayar: tanggalBayar,
      tanggal: tanggal,
      tanggalPembayaran: tanggalPembayaran,
      nominal: nominal,
      jumlah: jumlah,
      nominalBayar: nominalBayar,
      nominalPembayaran: nominalPembayaran,
      jumlahBayar: jumlahBayar,
      catatan: catatan,
      alokasi: alokasi,
      alokasis: alokasis,
      daftarAlokasi: daftarAlokasi,
      allocations: allocations,
      daftarAlokasis: daftarAlokasis,
    );
  }

  Future<Pembayaran> tambahPembayaran({
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) {
    return catatPembayaran(
      tanggalBayar: tanggalBayar,
      tanggal: tanggal,
      tanggalPembayaran: tanggalPembayaran,
      nominal: nominal,
      jumlah: jumlah,
      nominalBayar: nominalBayar,
      nominalPembayaran: nominalPembayaran,
      jumlahBayar: jumlahBayar,
      catatan: catatan,
      alokasi: alokasi,
      alokasis: alokasis,
      daftarAlokasi: daftarAlokasi,
      allocations: allocations,
      daftarAlokasis: daftarAlokasis,
    );
  }

  Future<Pembayaran> rekamPembayaran({
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) {
    return catatPembayaran(
      tanggalBayar: tanggalBayar,
      tanggal: tanggal,
      tanggalPembayaran: tanggalPembayaran,
      nominal: nominal,
      jumlah: jumlah,
      nominalBayar: nominalBayar,
      nominalPembayaran: nominalPembayaran,
      jumlahBayar: jumlahBayar,
      catatan: catatan,
      alokasi: alokasi,
      alokasis: alokasis,
      daftarAlokasi: daftarAlokasi,
      allocations: allocations,
      daftarAlokasis: daftarAlokasis,
    );
  }

  // ---------- Edit / hapus Pembayaran ----------

  Future<Pembayaran> _editPembayaranImpl({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
    List<String>? buktiFoto,
  }) async {
    // Resolve target payment id and base record.
    Pembayaran? base;
    String? resolvedId;
    if (first is Pembayaran) {
      base = first;
      resolvedId = first.id;
    } else if (first is String) {
      resolvedId = first;
    }
    for (final cand in [
      id,
      pembayaranId,
      paymentId,
      pembayaran,
      existing,
      payment,
      data,
      record,
    ]) {
      if (cand is Pembayaran) {
        base ??= cand;
        resolvedId ??= cand.id;
      } else if (cand is String) {
        resolvedId ??= cand;
      }
    }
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

    final tgl = _dateOnly(
      tanggalBayar ?? tanggal ?? tanggalPembayaran ?? base.tanggalBayar,
    );
    final nominalResolved =
        nominal ?? jumlah ?? nominalBayar ?? nominalPembayaran ?? jumlahBayar;
    final newNominal = nominalResolved ?? base.nominal;
    if (newNominal <= 0) {
      throw ArgumentError('Nominal pembayaran harus lebih dari 0');
    }

    final manual =
        alokasi ?? alokasis ?? daftarAlokasi ?? allocations ?? daftarAlokasis;

    if (manual != null) {
      _validasiAlokasi(manual, newNominal);
    }

    List<Alokasi> newAlokasi;
    if (manual != null) {
      newAlokasi = manual;
    } else {
      newAlokasi = List<Alokasi>.from(base.alokasi);
      // Trim allocations if they exceed new nominal.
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

  Future<void> _hapusPembayaranImpl({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
  }) async {
    String? resolvedId;
    Pembayaran? found;
    if (first is Pembayaran) {
      resolvedId = first.id;
      found = first;
    } else if (first is String) {
      resolvedId = first;
    }
    for (final cand in [
      id,
      pembayaranId,
      paymentId,
      pembayaran,
      existing,
      payment,
      data,
      record,
    ]) {
      if (cand is Pembayaran) {
        resolvedId ??= cand.id;
        found ??= cand;
      } else if (cand is String) {
        resolvedId ??= cand;
      }
    }
    if (resolvedId == null) {
      throw ArgumentError('id Pembayaran wajib diisi');
    }

    // Try to find perjanjianId from active payments.
    String? targetPerjanjianId = found?.perjanjianId;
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
    }
    targetPerjanjianId ??= (await _repository.ambilPerjanjianAktif())?.id;

    await _repository.hapusPembayaran(resolvedId);
    if (targetPerjanjianId != null) {
      await _sinkronkanKewajiban(targetPerjanjianId);
    }
  }

  Future<Pembayaran> _alokasikanSisaImpl({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) async {
    // Resolve payment.
    String? resolvedId;
    Pembayaran? base;
    if (first is Pembayaran) {
      base = first;
      resolvedId = first.id;
    } else if (first is String) {
      resolvedId = first;
    }
    for (final cand in [
      id,
      pembayaranId,
      paymentId,
      pembayaran,
      existing,
      payment,
      data,
      record,
    ]) {
      if (cand is Pembayaran) {
        base ??= cand;
        resolvedId ??= cand.id;
      } else if (cand is String) {
        resolvedId ??= cand;
      }
    }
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

  // ---------- Aliases: edit ----------

  Future<Pembayaran> editPembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
    List<String>? buktiFoto,
  }) => _editPembayaranImpl(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    tanggalBayar: tanggalBayar,
    tanggal: tanggal,
    tanggalPembayaran: tanggalPembayaran,
    nominal: nominal,
    jumlah: jumlah,
    nominalBayar: nominalBayar,
    nominalPembayaran: nominalPembayaran,
    jumlahBayar: jumlahBayar,
    catatan: catatan,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
    buktiFoto: buktiFoto,
  );

  Future<Pembayaran> ubahPembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
    List<String>? buktiFoto,
  }) => editPembayaran(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    tanggalBayar: tanggalBayar,
    tanggal: tanggal,
    tanggalPembayaran: tanggalPembayaran,
    nominal: nominal,
    jumlah: jumlah,
    nominalBayar: nominalBayar,
    nominalPembayaran: nominalPembayaran,
    jumlahBayar: jumlahBayar,
    catatan: catatan,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
    buktiFoto: buktiFoto,
  );

  Future<Pembayaran> perbaruiPembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
    List<String>? buktiFoto,
  }) => editPembayaran(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    tanggalBayar: tanggalBayar,
    tanggal: tanggal,
    tanggalPembayaran: tanggalPembayaran,
    nominal: nominal,
    jumlah: jumlah,
    nominalBayar: nominalBayar,
    nominalPembayaran: nominalPembayaran,
    jumlahBayar: jumlahBayar,
    catatan: catatan,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
    buktiFoto: buktiFoto,
  );

  Future<Pembayaran> updatePembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
    List<String>? buktiFoto,
  }) => editPembayaran(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    tanggalBayar: tanggalBayar,
    tanggal: tanggal,
    tanggalPembayaran: tanggalPembayaran,
    nominal: nominal,
    jumlah: jumlah,
    nominalBayar: nominalBayar,
    nominalPembayaran: nominalPembayaran,
    jumlahBayar: jumlahBayar,
    catatan: catatan,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
    buktiFoto: buktiFoto,
  );

  // ---------- Aliases: hapus ----------

  Future<void> hapusPembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
  }) => _hapusPembayaranImpl(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
  );

  Future<void> deletePembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
  }) => hapusPembayaran(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
  );

  Future<void> removePembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
  }) => hapusPembayaran(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
  );

  // ---------- Aliases: alokasi sisa ----------

  Future<Pembayaran> alokasikanSisa({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) => _alokasikanSisaImpl(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
  );

  Future<Pembayaran> lengkapiAlokasi({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) => alokasikanSisa(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
  );

  Future<Pembayaran> alokasiSisa({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) => alokasikanSisa(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
  );

  Future<Pembayaran> alokasikanSisaPembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) => alokasikanSisa(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
  );

  Future<Pembayaran> lengkapiAlokasiSisa({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
  }) => alokasikanSisa(
    first: first,
    id: id,
    pembayaranId: pembayaranId,
    paymentId: paymentId,
    pembayaran: pembayaran,
    existing: existing,
    payment: payment,
    data: data,
    record: record,
    alokasi: alokasi,
    alokasis: alokasis,
    daftarAlokasi: daftarAlokasi,
    allocations: allocations,
    daftarAlokasis: daftarAlokasis,
  );

  // ---------- Aliases: simpan (upsert-aware) ----------

  Future<Pembayaran> simpanPembayaran({
    Object? first,
    Object? id,
    Object? pembayaranId,
    Object? paymentId,
    Object? pembayaran,
    Object? existing,
    Object? payment,
    Object? data,
    Object? record,
    DateTime? tanggalBayar,
    DateTime? tanggal,
    DateTime? tanggalPembayaran,
    int? nominal,
    int? jumlah,
    int? nominalBayar,
    int? nominalPembayaran,
    int? jumlahBayar,
    String? catatan,
    List<Alokasi>? alokasi,
    List<Alokasi>? alokasis,
    List<Alokasi>? daftarAlokasi,
    List<Alokasi>? allocations,
    List<Alokasi>? daftarAlokasis,
    List<String>? buktiFoto,
  }) {
    final hasId =
        first != null ||
        id != null ||
        pembayaranId != null ||
        paymentId != null ||
        pembayaran != null ||
        existing != null ||
        payment != null ||
        data != null ||
        record != null;
    if (hasId) {
      return editPembayaran(
        first: first,
        id: id,
        pembayaranId: pembayaranId,
        paymentId: paymentId,
        pembayaran: pembayaran,
        existing: existing,
        payment: payment,
        data: data,
        record: record,
        tanggalBayar: tanggalBayar,
        tanggal: tanggal,
        tanggalPembayaran: tanggalPembayaran,
        nominal: nominal,
        jumlah: jumlah,
        nominalBayar: nominalBayar,
        nominalPembayaran: nominalPembayaran,
        jumlahBayar: jumlahBayar,
        catatan: catatan,
        alokasi: alokasi,
        alokasis: alokasis,
        daftarAlokasi: daftarAlokasi,
        allocations: allocations,
        daftarAlokasis: daftarAlokasis,
        buktiFoto: buktiFoto,
      );
    }
    return catatPembayaran(
      tanggalBayar: tanggalBayar,
      tanggal: tanggal,
      tanggalPembayaran: tanggalPembayaran,
      nominal: nominal,
      jumlah: jumlah,
      nominalBayar: nominalBayar,
      nominalPembayaran: nominalPembayaran,
      jumlahBayar: jumlahBayar,
      catatan: catatan,
      alokasi: alokasi,
      alokasis: alokasis,
      daftarAlokasi: daftarAlokasi,
      allocations: allocations,
      daftarAlokasis: daftarAlokasis,
    );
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

  Future<List<Kewajiban>> ambilDaftarKewajiban({String? perjanjianId}) {
    return _ambilKewajibanImpl(perjanjianId: perjanjianId);
  }

  Future<List<Kewajiban>> lihatKewajiban({String? perjanjianId}) {
    return _ambilKewajibanImpl(perjanjianId: perjanjianId);
  }

  Future<List<Kewajiban>> lihatDaftarKewajiban({String? perjanjianId}) {
    return _ambilKewajibanImpl(perjanjianId: perjanjianId);
  }

  Future<List<Kewajiban>> daftarKewajiban({String? perjanjianId}) {
    return _ambilKewajibanImpl(perjanjianId: perjanjianId);
  }

  Future<List<Kewajiban>> semuaKewajiban({String? perjanjianId}) {
    return _ambilKewajibanImpl(perjanjianId: perjanjianId);
  }

  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(String perjanjianId) {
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

  Future<List<Pembayaran>> ambilDaftarPembayaran({String? perjanjianId}) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }

  Future<List<Pembayaran>> lihatPembayaran({String? perjanjianId}) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }

  Future<List<Pembayaran>> lihatRiwayatPembayaran({String? perjanjianId}) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }

  Future<List<Pembayaran>> daftarPembayaran({String? perjanjianId}) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }

  Future<List<Pembayaran>> riwayatPembayaran({String? perjanjianId}) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }

  Future<List<Pembayaran>> ambilPembayaranUntukPerjanjian(String perjanjianId) {
    return _ambilRiwayatImpl(perjanjianId: perjanjianId);
  }
}
