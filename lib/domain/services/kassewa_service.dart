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
    final existing = await _repository.ambilKewajibanUntukPerjanjian(
      perjanjian.id,
    );
    final byNomor = {for (final k in existing) k.nomorPeriode: k};
    final batas = _dateOnly(hariIni);

    final generated = <Kewajiban>[];
    var nomor = 1;
    var mulai = _dateOnly(perjanjian.tanggalMulai);

    while (true) {
      final selesai = mulai.add(const Duration(days: panjangPeriodeHari - 1));
      final existingKewajiban = byNomor[nomor];
      generated.add(
        existingKewajiban ??
            _buatKewajibanAwal(
              perjanjian: perjanjian,
              nomorPeriode: nomor,
              periodeMulai: mulai,
              periodeSelesai: selesai,
            ),
      );

      // Stop once we've generated the period that contains "today" (current period),
      // or when today is before this period (generate at least the first period).
      if (!batas.isAfter(selesai)) {
        break;
      }

      nomor += 1;
      mulai = mulai.add(const Duration(days: panjangPeriodeHari));
    }

    // Persist any newly generated ones.
    final existingNomor = byNomor.keys.toSet();
    final baru = generated
        .where((k) => !existingNomor.contains(k.nomorPeriode))
        .toList();
    if (baru.isNotEmpty) {
      await _repository.simpanKewajiban(baru);
    }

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
      final sisa = k.totalJatuhTempo - alloc;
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

    final id = _newPaymentId(tgl);

    List<Alokasi> alokasiFinal;
    if (manual != null) {
      alokasiFinal = manual;
    } else {
      final kewajibanList = await _repository.ambilKewajibanUntukPerjanjian(
        perjanjian.id,
      );
      final open = kewajibanList
          .where((k) => k.status != StatusKewajiban.lunas)
          .toList()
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

  // simpanPembayaran alias for repository-style naming
  Future<Pembayaran> simpanPembayaran({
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

  Future<List<Kewajiban>> _ambilKewajibanImpl({String? perjanjianId}) async {
    PerjanjianSewa? perjanjian;
    if (perjanjianId != null) {
      final aktif = await _repository.ambilPerjanjianAktif();
      if (aktif != null && aktif.id == perjanjianId) perjanjian = aktif;
    } else {
      perjanjian = await _repository.ambilPerjanjianAktif();
    }
    if (perjanjian == null) return <Kewajiban>[];
    await _pastikanKewajibanTerbentuk(perjanjian, _clock.today());
    final list = await _repository.ambilKewajibanUntukPerjanjian(perjanjian.id);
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
    PerjanjianSewa? perjanjian;
    if (perjanjianId != null) {
      final aktif = await _repository.ambilPerjanjianAktif();
      if (aktif != null && aktif.id == perjanjianId) perjanjian = aktif;
    } else {
      perjanjian = await _repository.ambilPerjanjianAktif();
    }
    if (perjanjian == null) return <Pembayaran>[];
    final list = await _repository.ambilPembayaranUntukPerjanjian(perjanjian.id);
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
