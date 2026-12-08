import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('siklus hidup Perjanjian Sewa & perubahan tarif', () {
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

    test('nonaktif menolak tanggal berakhir sebelum tanggal mulai', () async {
      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 10),
        tarifPerPeriode: 600000,
      );

      expect(
        () => service.nonaktifkanPerjanjianSewa(
          tanggalBerakhir: DateTime(2026, 1, 9),
        ),
        throwsArgumentError,
      );
    });

    test('nonaktif menolak tanggal berakhir setelah hari ini', () async {
      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );

      expect(
        () => service.nonaktifkanPerjanjianSewa(
          tanggalBerakhir: DateTime(2026, 1, 16),
        ),
        throwsArgumentError,
      );
    });

    test('nonaktif mempertahankan Periode yang sudah ada', () async {
      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      final p = await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      final sebelum = await service.ambilKewajiban(perjanjianId: p.id);
      expect(sebelum, hasLength(3));

      await service.nonaktifkanPerjanjianSewa(
        tanggalBerakhir: DateTime(2026, 1, 10),
      );

      final sesudah = await service.ambilKewajiban(perjanjianId: p.id);
      expect(sesudah, hasLength(3));
      expect(sesudah.map((k) => k.nomorPeriode), containsAll(<int>[1, 2, 3]));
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
  });
}
