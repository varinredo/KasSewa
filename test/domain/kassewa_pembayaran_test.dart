import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Pembayaran FIFO', () {
    late InMemoryKasSewaRepository repository;
    late FakeClock clock;
    late KasSewaService service;

    setUp(() {
      repository = InMemoryKasSewaRepository();
      clock = FakeClock(DateTime(2026, 1, 15));
      service = KasSewaService(repository: repository, clock: clock);
    });

    Future<void> setup() async {
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
    }

    test('FIFO parsial dan lunas penuh', () async {
      await setup();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 900000,
      );

      final ks = await service.ambilKewajiban();
      expect(ks[0].status, StatusKewajiban.lunas);
      expect(ks[0].sisa, 0);
      expect(ks[1].status, StatusKewajiban.sebagian);
      expect(ks[1].sisa, 300000);
      expect(ks[1].totalDialokasikan, 300000);
    });

    test('bayar gabungan multi-periode penuh', () async {
      await setup();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 1200000,
      );

      final ks = await service.ambilKewajiban();
      expect(ks[0].status, StatusKewajiban.lunas);
      expect(ks[1].status, StatusKewajiban.lunas);
      expect(ks[1].sisa, 0);
    });

    test('pembayaran parsial satu periode', () async {
      await setup();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 200000,
      );

      final ks = await service.ambilKewajiban();
      expect(ks[0].status, StatusKewajiban.sebagian);
      expect(ks[0].sisa, 400000);
      expect(ks[0].totalDialokasikan, 200000);
    });

    test('terlambat turunan', () async {
      await setup();
      final ks = await service.ambilKewajiban();
      expect(ks[0].terlambatPada(DateTime(2026, 1, 15)), isTrue);
      expect(ks[2].terlambatPada(DateTime(2026, 1, 15)), isFalse);
    });

    test('riwayat pembayaran menampilkan alokasi', () async {
      await setup();
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 600000,
        catatan: 'cash',
      );

      final riwayat = await service.ambilRiwayatPembayaran();
      expect(riwayat.length, 1);
      expect(riwayat.first.nominal, 600000);
      expect(riwayat.first.totalDialokasikan, 600000);
      expect(riwayat.first.catatan, 'cash');
    });

    test(
      'sisa belum dialokasikan saat overpay melebihi kewajiban terbuka',
      () async {
        await setup();
        final p = await service.catatPembayaran(
          tanggalBayar: DateTime(2026, 1, 16),
          nominal: 5000000,
        );
        expect(p.totalDialokasikan, 1800000);
        expect(p.sisaBelumDialokasikan, 3200000);
      },
    );
  });
}
