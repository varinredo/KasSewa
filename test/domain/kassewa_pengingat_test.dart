import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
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
}
