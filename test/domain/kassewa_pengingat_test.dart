import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/models/pengaturan_pengingat.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Pengingat notifikasi lokal', () {
    late InMemoryKasSewaRepository repository;
    late FakeClock clock;
    late KasSewaService service;

    setUp(() {
      repository = InMemoryKasSewaRepository();
      clock = FakeClock(DateTime(2026, 1, 7));
      service = KasSewaService(repository: repository, clock: clock);
    });

    Future<void> setup() async {
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
    }

    test('aturPengingat default 08:00', () async {
      await setup();
      final p = await service.aturPengingat();
      expect(p.jam, PengaturanPengingat.jamDefault);
      expect(p.menit, PengaturanPengingat.menitDefault);
      final stored = await repository.ambilPengaturanPengingat();
      expect(stored?.jam, 8);
      expect(stored?.menit, 0);
    });

    test('aturPengingat mengubah jam dan menit', () async {
      await setup();
      final p = await service.aturPengingat(aktif: true, jam: 9, menit: 15);
      expect(p.aktif, isTrue);
      expect(p.jam, 9);
      expect(p.menit, 15);
    });

    test('aturPengingat menonaktifkan pengingat', () async {
      await setup();
      await service.aturPengingat(aktif: true, jam: 8, menit: 0);
      final p = await service.aturPengingat(aktif: false, jam: 8, menit: 0);
      expect(p.aktif, isFalse);
    });

    test('aturPengingat menolak jam/menit tidak valid', () async {
      await setup();
      expect(
        () => service.aturPengingat(aktif: true, jam: 24, menit: 0),
        throwsArgumentError,
      );
      expect(
        () => service.aturPengingat(aktif: true, jam: 8, menit: 60),
        throwsArgumentError,
      );
    });

    test('eligibilitas due day, belum lunas, setting aktif', () async {
      await setup();
      await service.aturPengingat(aktif: true, jam: 8, menit: 0);
      final ks = await service.ambilKewajiban();
      final k = ks.first;
      expect(
        await service.eligibilitasPengingat(k, DateTime(2026, 1, 7)),
        isTrue,
      );
      expect(
        await service.eligibilitasPengingat(k, DateTime(2026, 1, 8)),
        isFalse,
      );
    });

    test('eligibilitas false jika Kewajiban lunas', () async {
      await setup();
      await service.aturPengingat(aktif: true, jam: 8, menit: 0);
      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 7),
        nominal: 600000,
      );
      final ks = await service.ambilKewajiban();
      final k = ks.first;
      expect(k.status, StatusKewajiban.lunas);
      expect(
        await service.eligibilitasPengingat(k, DateTime(2026, 1, 7)),
        isFalse,
      );
    });

    test('eligibilitas false jika setting nonaktif', () async {
      await setup();
      await service.aturPengingat(aktif: false, jam: 8, menit: 0);
      final ks = await service.ambilKewajiban();
      final k = ks.first;
      expect(
        await service.eligibilitasPengingat(k, DateTime(2026, 1, 7)),
        isFalse,
      );
    });
  });

  group('Sinkronisasi jadwal pengingat', () {
    late KasSewaService service;
    late FakePengingatScheduler scheduler;

    Future<void> buatService(DateTime hariIni) async {
      scheduler = FakePengingatScheduler();
      service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(hariIni),
        scheduler: scheduler,
      );
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
      scheduler.dijadwalkan.clear();
      scheduler.dibatalkan.clear();
    }

    Future<Kewajiban> periode(int nomor) async {
      final list = await service.ambilKewajiban();
      return list.firstWhere((k) => k.nomorPeriode == nomor);
    }

    test(
      'menjadwalkan Tagihan yang jatuh tempo hari ini dan berikutnya',
      () async {
        await buatService(DateTime(2026, 1, 7));
        await service.sinkronkanPengingat();

        expect(scheduler.dijadwalkan.map((k) => k.nomorPeriode), contains(1));
        expect(
          scheduler.pengaturanTerakhir?.jam,
          PengaturanPengingat.jamDefault,
        );
      },
    );

    test(
      'membatalkan Tagihan lewat jatuh tempo, menjadwalkan yang hari ini',
      () async {
        await buatService(DateTime(2026, 1, 14));
        final p1 = await periode(1);
        await service.sinkronkanPengingat();

        expect(scheduler.dijadwalkan.map((k) => k.nomorPeriode), contains(2));
        expect(scheduler.dibatalkan, contains(p1.id));
      },
    );

    test('membatalkan pengingat saat Tagihan menjadi lunas', () async {
      await buatService(DateTime(2026, 1, 7));
      final p1 = await periode(1);
      await service.sinkronkanPengingat();

      await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 7),
        nominal: 600000,
      );

      expect(scheduler.dibatalkan, contains(p1.id));
    });

    test('membatalkan pengingat saat pengaturan dinonaktifkan', () async {
      await buatService(DateTime(2026, 1, 7));
      final p1 = await periode(1);

      await service.aturPengingat(aktif: false);

      expect(scheduler.dibatalkan, contains(p1.id));
    });

    test('menyinkronkan ulang setelah Penyesuaian berubah', () async {
      await buatService(DateTime(2026, 1, 7));
      final p1 = await periode(1);

      await service.tambahPenyesuaian(
        kewajiban: p1,
        tipe: TipePenyesuaian.biayaTambahan,
        nominal: 50000,
        alasan: 'Servis AC',
      );

      expect(scheduler.dijadwalkan.map((k) => k.id), contains(p1.id));
    });

    test('menyinkronkan ulang setelah tarif berubah', () async {
      await buatService(DateTime(2026, 1, 7));

      await service.ubahTarif(
        tarifBaru: 700000,
        tanggalBerlaku: DateTime(2026, 1, 7),
      );

      expect(scheduler.dijadwalkan, isNotEmpty);
    });

    test('menyinkronkan ulang setelah Perjanjian Sewa diedit', () async {
      await buatService(DateTime(2026, 1, 7));

      await service.editPerjanjianSewa(namaPemberiSewa: 'Budi');

      expect(scheduler.dijadwalkan, isNotEmpty);
    });

    test('menyinkronkan ulang setelah Sewa dinonaktifkan', () async {
      await buatService(DateTime(2026, 1, 14));
      final p2 = await periode(2);

      await service.nonaktifkanPerjanjianSewa(
        tanggalBerakhir: DateTime(2026, 1, 14),
      );

      expect(scheduler.dijadwalkan, isEmpty);
      expect(scheduler.dibatalkan, contains(p2.id));
    });
  });
}
