import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/dashboard_state.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';
import 'package:kassewa/domain/repositories/kassewa_repository.dart';
import 'package:kassewa/domain/services/clock.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

void main() {
  group('KasSewaService', () {
    late InMemoryKasSewaRepository repository;
    late FakeClock clock;
    late KasSewaService service;

    setUp(() {
      repository = InMemoryKasSewaRepository();
      clock = FakeClock(DateTime(2026, 1, 15));
      service = KasSewaService(repository: repository, clock: clock);
    });

    test('tanpa Perjanjian Sewa, dashboard minta setup', () async {
      final state = await service.lihatDashboard();

      expect(state, isA<DashboardButuhSetup>());
    });

    test('buat Perjanjian Sewa menyimpan field wajib dan opsional', () async {
      final perjanjian = await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
        namaPemberiSewa: 'Pak Budi',
        identitasMobil: 'B 1234 CD',
        catatan: 'Catatan awal',
      );

      expect(perjanjian.tanggalMulai, DateTime(2026, 1, 1));
      expect(perjanjian.tarifPerPeriode, 600000);
      expect(perjanjian.namaPemberiSewa, 'Pak Budi');
      expect(perjanjian.identitasMobil, 'B 1234 CD');
      expect(perjanjian.catatan, 'Catatan awal');
      expect(perjanjian.aktif, isTrue);

      final state = await service.lihatDashboard();
      expect(state, isA<DashboardAktif>());
    });

    test('buat Perjanjian Sewa memakai tarif default 600000 saat diminta default', () async {
      final perjanjian = await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: KasSewaService.tarifDefaultPerPeriode,
      );

      expect(perjanjian.tarifPerPeriode, 600000);
      expect(perjanjian.namaPemberiSewa, isNull);
      expect(perjanjian.identitasMobil, isNull);
      expect(perjanjian.catatan, isNull);
    });

    test('buat Perjanjian Sewa menolak tarif tidak valid', () async {
      expect(
        () => service.buatPerjanjianSewa(
          tanggalMulai: DateTime(2026, 1, 1),
          tarifPerPeriode: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => service.buatPerjanjianSewa(
          tanggalMulai: DateTime(2026, 1, 1),
          tarifPerPeriode: -1000,
        ),
        throwsArgumentError,
      );
    });

    test('tidak boleh ada dua Perjanjian Sewa aktif', () async {
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );

      expect(
        () => service.buatPerjanjianSewa(
          tanggalMulai: DateTime(2026, 2, 1),
          tarifPerPeriode: 600000,
        ),
        throwsStateError,
      );
    });

    test(
      'generate Periode Sewa 7 hari berurutan sampai periode berjalan saja',
      () async {
        clock = FakeClock(DateTime(2026, 1, 15));
        service = KasSewaService(repository: repository, clock: clock);

        await service.buatPerjanjianSewa(
          tanggalMulai: DateTime(2026, 1, 1),
          tarifPerPeriode: 600000,
        );

        final kewajiban = await repository.ambilKewajibanUntukPerjanjian(
          'ps_20260101',
        );
        kewajiban.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));

        expect(kewajiban.map((k) => k.nomorPeriode).toList(), [1, 2, 3]);
        expect(kewajiban[0].periodeMulai, DateTime(2026, 1, 1));
        expect(kewajiban[0].periodeSelesai, DateTime(2026, 1, 7));
        expect(kewajiban[1].periodeMulai, DateTime(2026, 1, 8));
        expect(kewajiban[1].periodeSelesai, DateTime(2026, 1, 14));
        expect(kewajiban[2].periodeMulai, DateTime(2026, 1, 15));
        expect(kewajiban[2].periodeSelesai, DateTime(2026, 1, 21));
      },
    );

    test('jatuh tempo adalah hari terakhir Periode Sewa (bayar di belakang)', () async {
      clock = FakeClock(DateTime(2026, 1, 10));
      service = KasSewaService(repository: repository, clock: clock);

      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );

      final kewajiban = await repository.ambilKewajibanUntukPerjanjian(
        'ps_20260101',
      );
      kewajiban.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));

      expect(kewajiban[0].jatuhTempo, DateTime(2026, 1, 7));
      expect(kewajiban[0].jatuhTempo, kewajiban[0].periodeSelesai);
      expect(kewajiban[1].jatuhTempo, DateTime(2026, 1, 14));
    });

    test('Kewajiban baru berstatus Belum Bayar dengan sisa = nominal dasar', () async {
      clock = FakeClock(DateTime(2026, 1, 1));
      service = KasSewaService(repository: repository, clock: clock);

      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );

      final kewajiban = await repository.ambilKewajibanUntukPerjanjian(
        'ps_20260101',
      );
      final k = kewajiban.single;

      expect(k.status, StatusKewajiban.belumBayar);
      expect(k.nominalPokok, 600000);
      expect(k.totalPenyesuaian, 0);
      expect(k.totalJatuhTempo, 600000);
      expect(k.totalDialokasikan, 0);
      expect(k.sisa, 600000);
    });

    test(
      'dashboard menampilkan Kewajiban periode berjalan dan total Tunggakan',
      () async {
        clock = FakeClock(DateTime(2026, 1, 15));
        service = KasSewaService(repository: repository, clock: clock);

        await service.buatPerjanjianSewa(
          tanggalMulai: DateTime(2026, 1, 1),
          tarifPerPeriode: 600000,
        );

        final state = await service.lihatDashboard();
        expect(state, isA<DashboardAktif>());
        final aktif = state as DashboardAktif;

        expect(aktif.kewajibanPeriodeBerjalan.nomorPeriode, 3);
        expect(aktif.kewajibanPeriodeBerjalan.jatuhTempo, DateTime(2026, 1, 21));
        expect(aktif.kewajibanPeriodeBerjalan.totalJatuhTempo, 600000);
        expect(aktif.kewajibanPeriodeBerjalan.sisa, 600000);
        expect(aktif.kewajibanPeriodeBerjalan.status, StatusKewajiban.belumBayar);

        // P1 due 2026-01-07 dan P2 due 2026-01-14 sudah lewat, P3 belum.
        expect(aktif.totalTunggakan, 1200000);
      },
    );

    test('hari jatuh tempo belum dihitung terlambat/tunggakan', () async {
      clock = FakeClock(DateTime(2026, 1, 7));
      service = KasSewaService(repository: repository, clock: clock);

      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );

      final state = await service.lihatDashboard() as DashboardAktif;
      expect(state.kewajibanPeriodeBerjalan.nomorPeriode, 1);
      expect(state.totalTunggakan, 0);
      expect(state.kewajibanPeriodeBerjalan.terlambatPada(DateTime(2026, 1, 7)), isFalse);
      expect(state.kewajibanPeriodeBerjalan.terlambatPada(DateTime(2026, 1, 8)), isTrue);
    });

    test('sebelum tanggal mulai, periode pertama tetap jadi periode berjalan', () async {
      clock = FakeClock(DateTime(2025, 12, 30));
      service = KasSewaService(repository: repository, clock: clock);

      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );

      final state = await service.lihatDashboard() as DashboardAktif;
      expect(state.kewajibanPeriodeBerjalan.nomorPeriode, 1);
      expect(state.kewajibanPeriodeBerjalan.periodeMulai, DateTime(2026, 1, 1));
      expect(state.totalTunggakan, 0);
    });
  });
}

class FakeClock implements Clock {
  FakeClock(this._now);
  final DateTime _now;

  @override
  DateTime today() => DateTime(_now.year, _now.month, _now.day);
}

class InMemoryKasSewaRepository implements KasSewaRepository {
  PerjanjianSewa? _aktif;
  final List<Kewajiban> _kewajiban = [];

  @override
  Future<PerjanjianSewa?> ambilPerjanjianAktif() async => _aktif;

  @override
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian) async {
    _aktif = perjanjian;
  }

  @override
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(
    String perjanjianId,
  ) async {
    return _kewajiban.where((k) => k.perjanjianId == perjanjianId).toList();
  }

  @override
  Future<void> simpanKewajiban(List<Kewajiban> kewajiban) async {
    for (final k in kewajiban) {
      _kewajiban.removeWhere((e) => e.id == k.id);
      _kewajiban.add(k);
    }
  }
}
