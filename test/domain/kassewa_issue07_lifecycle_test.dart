import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Issue 07 - siklus hidup perjanjian & perubahan tarif', () {
    test(
      'nonaktif menghentikan generate periode setelah tanggal berakhir',
      () async {
        final repo = InMemoryKasSewaRepository();
        final clock1 = FakeClock(DateTime(2026, 1, 15));
        final service1 = KasSewaService(repository: repo, clock: clock1);
        final p = await service1.buatPerjanjianSewa(
          tanggalMulai: DateTime(2026, 1, 1),
          tarifPerPeriode: 600000,
        );
        await service1.nonaktifkanPerjanjianSewa(
          tanggalBerakhir: DateTime(2026, 1, 10),
        );

        final clock2 = FakeClock(DateTime(2026, 1, 20));
        final service2 = KasSewaService(repository: repo, clock: clock2);
        final ks = await service2.ambilKewajiban(perjanjianId: p.id);
        expect(ks.length, 3);
        expect(ks.any((k) => k.nomorPeriode == 4), isFalse);
      },
    );

    test('riwayat tetap dapat diambil setelah nonaktif', () async {
      final repo = InMemoryKasSewaRepository();
      final clock = FakeClock(DateTime(2026, 1, 15));
      final service = KasSewaService(repository: repo, clock: clock);
      final p = await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      await service.nonaktifkanPerjanjianSewa(
        tanggalBerakhir: DateTime(2026, 1, 10),
      );
      final ks = await service.ambilKewajiban(perjanjianId: p.id);
      expect(ks, isNotEmpty);
    });

    test('perubahan tarif ke depan menjaga snapshot lama', () async {
      final repo = InMemoryKasSewaRepository();
      final clock = FakeClock(DateTime(2026, 1, 15));
      final service = KasSewaService(repository: repo, clock: clock);
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      await service.ubahTarif(
        tarifBaru: 700000,
        tanggalBerlaku: DateTime(2026, 1, 8),
      );
      final ks = await service.ambilKewajiban();
      ks.sort((a, b) => a.nomorPeriode.compareTo(b.nomorPeriode));
      expect(ks[0].nominalPokok, 600000);
      expect(ks[1].nominalPokok, 700000);
      expect(ks[2].nominalPokok, 700000);
    });

    test('ubah tarif menolak tanggal sebelum tanggal mulai', () async {
      final repo = InMemoryKasSewaRepository();
      final clock = FakeClock(DateTime(2026, 1, 15));
      final service = KasSewaService(repository: repo, clock: clock);
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 8),
        tarifPerPeriode: 600000,
      );

      expect(
        () => service.ubahTarif(
          tarifBaru: 700000,
          tanggalBerlaku: DateTime(2026, 1, 1),
        ),
        throwsArgumentError,
      );
    });
  });
}
