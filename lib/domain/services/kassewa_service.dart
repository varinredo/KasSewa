import '../models/dashboard_state.dart';
import '../models/kewajiban.dart';
import '../models/perjanjian_sewa.dart';
import '../repositories/kassewa_repository.dart';
import 'clock.dart';

class KasSewaService {
  KasSewaService({
    required KasSewaRepository repository,
    required Clock clock,
  }) : _repository = repository,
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
        existingKewajiban ?? _buatKewajibanAwal(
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

    final semua = [...existing, ...baru]
      ..sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
    return semua;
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
}
