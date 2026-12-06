import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/dashboard_state.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Issue 03 - Perjanjian Sewa Nonaktif', () {
    test('transisi setup -> aktif -> nonaktif dan perhitungan total', () async {
      final repo = InMemoryKasSewaRepository();
      final clock = FakeClock(DateTime(2026, 1, 15));
      final service = KasSewaService(repository: repo, clock: clock);

      // setup
      final setup = await service.lihatDashboard();
      expect(setup, isA<DashboardButuhSetup>());

      // aktif
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 600000,
      );
      final aktif = await service.lihatDashboard();
      expect(aktif, isA<DashboardAktif>());

      // nonaktif
      await service.nonaktifkanPerjanjianSewa(
        tanggalBerakhir: DateTime(2026, 1, 10),
      );
      final nonaktif = await service.lihatDashboard();
      expect(nonaktif, isA<DashboardNonaktif>());
      final d = nonaktif as DashboardNonaktif;

      expect(d.jumlahPeriode, greaterThan(0));
      expect(d.totalDibayar, 600000);
      expect(d.totalTunggakan, greaterThanOrEqualTo(0));
      expect(d.perjanjian.aktif, isFalse);
      expect(d.perjanjian.tanggalBerakhir, DateTime(2026, 1, 10));
    });

    test('totalDibayar menjumlah nominal Pembayaran bukan alokasi', () async {
      final repo = InMemoryKasSewaRepository();
      final clock = FakeClock(DateTime(2026, 1, 15));
      final service = KasSewaService(repository: repo, clock: clock);
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      // pembayaran dengan alokasi sebagian (sisa belum dialokasikan)
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 10),
        nominal: 300000,
      );
      await service.nonaktifkanPerjanjianSewa(
        tanggalBerakhir: DateTime(2026, 1, 10),
      );
      final d = await service.lihatDashboard() as DashboardNonaktif;
      expect(d.totalDibayar, 300000);
    });
  });
}
