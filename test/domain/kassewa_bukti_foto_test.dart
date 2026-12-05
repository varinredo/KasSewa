import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Bukti Foto metadata', () {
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

    test('catat pembayaran menyimpan bukti foto', () async {
      await setup();
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 600000,
        buktiFoto: const ['foto1.jpg', 'foto2.jpg'],
      );
      expect(p.buktiFoto, ['foto1.jpg', 'foto2.jpg']);
      final riw = await service.ambilRiwayatPembayaran();
      expect(riw.first.buktiFoto, ['foto1.jpg', 'foto2.jpg']);
    });

    test(
      'edit pembayaran mempertahankan bukti foto bila tidak diberikan',
      () async {
        await setup();
        final p = await service.catatPembayaran(
          tanggalBayar: DateTime(2026, 1, 16),
          nominal: 600000,
          buktiFoto: const ['foto1.jpg'],
        );
        await service.editPembayaran(id: p.id, nominal: 300000);
        final riw = await service.ambilRiwayatPembayaran();
        expect(riw.first.buktiFoto, ['foto1.jpg']);
      },
    );

    test('edit pembayaran mengganti daftar bukti foto', () async {
      await setup();
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 600000,
        buktiFoto: const ['foto1.jpg'],
      );
      await service.editPembayaran(id: p.id, buktiFoto: const ['foto2.jpg']);
      final riw = await service.ambilRiwayatPembayaran();
      expect(riw.first.buktiFoto, ['foto2.jpg']);
    });

    test('hapus pembayaran menghilangkan record berlampiran', () async {
      await setup();
      final p = await service.catatPembayaran(
        tanggalBayar: DateTime(2026, 1, 16),
        nominal: 600000,
        buktiFoto: const ['foto1.jpg'],
      );
      await service.hapusPembayaran(id: p.id);
      final riw = await service.ambilRiwayatPembayaran();
      expect(riw, isEmpty);
    });

    test('penyesuaian menyimpan dan mengedit bukti foto', () async {
      await setup();
      final ks = await service.ambilKewajiban();
      final adj = await service.tambahPenyesuaian(
        kewajibanId: ks.first.id,
        tipe: TipePenyesuaian.potongan,
        nominal: 100000,
        alasan: 'servis',
        buktiFoto: const ['adj1.jpg'],
      );
      expect(adj.buktiFoto, ['adj1.jpg']);
      await service.editPenyesuaian(
        id: adj.id,
        buktiFoto: const ['adj2.jpg', 'adj3.jpg'],
      );
      final list = await service.ambilPenyesuaian(kewajibanId: ks.first.id);
      expect(list.first.buktiFoto, ['adj2.jpg', 'adj3.jpg']);
    });

    test('hapus penyesuaian menghilangkan record berlampiran', () async {
      await setup();
      final ks = await service.ambilKewajiban();
      final adj = await service.tambahPenyesuaian(
        kewajibanId: ks.first.id,
        tipe: TipePenyesuaian.potongan,
        nominal: 100000,
        alasan: 'servis',
        buktiFoto: const ['adj1.jpg'],
      );
      await service.hapusPenyesuaian(adj.id);
      final list = await service.ambilPenyesuaian(kewajibanId: ks.first.id);
      expect(list, isEmpty);
    });
  });
}
