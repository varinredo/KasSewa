import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('recalculation Penyesuaian', () {
    late KasSewaService service;
    late Kewajiban awal;

    setUp(() async {
      service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      awal = (await service.ambilKewajiban()).first;
    });

    Future<Kewajiban> kewajibanPertama() async {
      return (await service.ambilKewajiban()).first;
    }

    test('potongan menurunkan total dan sisa Kewajiban', () async {
      await service.tambahPenyesuaian(
        kewajiban: awal,
        tipe: TipePenyesuaian.potongan,
        nominal: 50000,
        alasan: 'Diskon',
      );

      final k = await kewajibanPertama();
      expect(k.totalPenyesuaian, -50000);
      expect(k.totalJatuhTempo, 550000);
      expect(k.totalDialokasikan, 0);
      expect(k.sisa, 550000);
      expect(k.status, StatusKewajiban.belumBayar);
    });

    test('biaya tambahan menaikkan total dan sisa Kewajiban', () async {
      await service.tambahPenyesuaian(
        kewajiban: awal,
        tipe: TipePenyesuaian.biayaTambahan,
        nominal: 25000,
        alasan: 'Denda',
      );

      final k = await kewajibanPertama();
      expect(k.totalPenyesuaian, 25000);
      expect(k.totalJatuhTempo, 625000);
      expect(k.sisa, 625000);
      expect(k.status, StatusKewajiban.belumBayar);
    });

    test('edit Penyesuaian menghitung ulang total, sisa, dan status', () async {
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 8),
        nominal: 550000,
      );
      expect((await kewajibanPertama()).status, StatusKewajiban.sebagian);

      final p = await service.tambahPenyesuaian(
        kewajiban: awal,
        tipe: TipePenyesuaian.potongan,
        nominal: 50000,
        alasan: 'Diskon',
      );

      var k = await kewajibanPertama();
      expect(k.totalJatuhTempo, 550000);
      expect(k.sisa, 0);
      expect(k.status, StatusKewajiban.lunas);

      await service.editPenyesuaian(
        id: p.id,
        tipe: TipePenyesuaian.biayaTambahan,
        nominal: 25000,
        alasan: 'Denda',
      );

      k = await kewajibanPertama();
      expect(k.totalPenyesuaian, 25000);
      expect(k.totalJatuhTempo, 625000);
      expect(k.sisa, 75000);
      expect(k.status, StatusKewajiban.sebagian);
    });

    test('hapus Penyesuaian mengembalikan total, sisa, dan status', () async {
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 8),
        nominal: 550000,
      );
      final p = await service.tambahPenyesuaian(
        kewajiban: awal,
        tipe: TipePenyesuaian.potongan,
        nominal: 50000,
        alasan: 'Diskon',
      );
      expect((await kewajibanPertama()).status, StatusKewajiban.lunas);

      await service.hapusPenyesuaian(p.id);

      final k = await kewajibanPertama();
      expect(k.totalPenyesuaian, 0);
      expect(k.totalJatuhTempo, 600000);
      expect(k.sisa, 50000);
      expect(k.status, StatusKewajiban.sebagian);
    });
  });
}
