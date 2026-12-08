import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Pembayaran edit/hapus', () {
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

    test('edit nominal dan tanggal memperbarui alokasi/status', () async {
      await setup();
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 600000,
      );
      await service.editPembayaran(
        id: p.id,
        tanggalBayar: DateTime(2026, 1, 17),
        nominal: 300000,
      );
      final ks = await service.ambilKewajiban();
      expect(ks[0].totalDialokasikan, 300000);
      final riw = await service.ambilRiwayatPembayaran();
      expect(riw.first.tanggalBayar, DateTime(2026, 1, 17));
      expect(riw.first.nominal, 300000);
      expect(riw.first.sisaBelumDialokasikan, 0);
    });

    test('hapus pembayaran menghilangkan alokasi dan status kembali', () async {
      await setup();
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 600000,
      );
      await service.hapusPembayaran(id: p.id);
      final ks = await service.ambilKewajiban();
      expect(ks[0].totalDialokasikan, 0);
      expect(ks[0].status, StatusKewajiban.belumBayar);
      final riw = await service.ambilRiwayatPembayaran();
      expect(riw.length, 0);
    });

    test('sisa yang tidak muat di Tagihan yang ada tetap tersimpan', () async {
      await setup();
      final jumlahAwal = (await service.ambilKewajiban()).length;
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 5000000,
      );
      expect(p.sisaBelumDialokasikan, 3200000);
      final riw = await service.ambilRiwayatPembayaran();
      expect(riw.first.sisaBelumDialokasikan, 3200000);

      final updated = await service.alokasikanSisa(id: p.id);

      expect(updated.sisaBelumDialokasikan, 3200000);
      final kewajiban = await service.ambilKewajiban();
      // Tanpa Periode baru.
      expect(kewajiban.length, jumlahAwal);
      expect(kewajiban.every((k) => k.status == StatusKewajiban.lunas), isTrue);
    });

    test('sisa dibagikan FIFO ke Tagihan yang ada', () async {
      await setup();
      final jumlahAwal = (await service.ambilKewajiban()).length;
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 900000,
        alokasi: const [],
      );

      final updated = await service.alokasikanSisa(id: p.id);

      expect(updated.sisaBelumDialokasikan, 0);
      final kewajiban = await service.ambilKewajiban();
      // Tanpa Periode baru.
      expect(kewajiban.length, jumlahAwal);
      expect(kewajiban[0].totalDialokasikan, 600000);
      expect(kewajiban[1].totalDialokasikan, 300000);
      expect(kewajiban[2].totalDialokasikan, 0);
    });

    test('edit dengan alokasi kosong menghapus semua rincian', () async {
      await setup();
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 600000,
      );
      expect((await service.ambilKewajiban()).first.totalDialokasikan, 600000);

      await service.editPembayaran(id: p.id, alokasi: const []);

      final tersimpan = (await service.ambilRiwayatPembayaran()).single;
      expect(tersimpan.alokasi, isEmpty);
      expect((await service.ambilKewajiban()).first.totalDialokasikan, 0);
    });
  });
}
