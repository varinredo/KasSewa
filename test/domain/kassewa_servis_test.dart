import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/models/catatan_servis.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Servis', () {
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

    test(
      'menyimpan Catatan Servis dan membacanya di riwayat terbaru dulu',
      () async {
        final lama = await service.tambahCatatanServis(
          tanggalServis: DateTime(2026, 1, 5),
          jenis: 'Ganti oli',
          biaya: 350000,
        );
        final baru = await service.tambahCatatanServis(
          tanggalServis: DateTime(2026, 1, 10),
          jenis: 'Servis AC',
          biaya: 150000,
          keterangan: 'AC kurang dingin',
          buktiFoto: const ['foto-ac.jpg'],
        );

        final riwayat = await service.ambilRiwayatServis();
        expect(riwayat.map((e) => e.id), [baru.id, lama.id]);
        expect(riwayat.first.keterangan, 'AC kurang dingin');
        expect(riwayat.first.buktiFoto, ['foto-ac.jpg']);
      },
    );

    test(
      'menolak Servis tanpa jenis atau dengan biaya tidak positif',
      () async {
        await expectLater(
          service.tambahCatatanServis(
            tanggalServis: DateTime(2026, 1, 9),
            jenis: '   ',
            biaya: 100000,
          ),
          throwsArgumentError,
        );
        await expectLater(
          service.tambahCatatanServis(
            tanggalServis: DateTime(2026, 1, 9),
            jenis: 'Ganti oli',
            biaya: 0,
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      'menautkan Servis membuat tepat satu Penyesuaian biaya tambahan',
      () async {
        final catatan = await service.tambahCatatanServis(
          tanggalServis: DateTime(2026, 1, 9),
          jenis: 'Ganti oli',
          biaya: 100000,
          kewajiban: awal,
        );

        final penyesuaian = await service.ambilPenyesuaian(
          kewajibanId: awal.id,
        );
        expect(penyesuaian, hasLength(1));
        final p = penyesuaian.single;
        expect(p.servisId, catatan.id);
        expect(p.tipe, TipePenyesuaian.biayaTambahan);
        expect(p.nominal, 100000);
        expect(p.alasan, 'Servis: Ganti oli');
        expect(p.tanggalPenyesuaian, DateTime(2026, 1, 9));

        final k = await kewajibanPertama();
        expect(k.totalJatuhTempo, 700000);
        expect(k.sisa, 700000);
      },
    );

    test('Servis tanpa tautan tidak membuat Penyesuaian', () async {
      await service.tambahCatatanServis(
        tanggalServis: DateTime(2026, 1, 9),
        jenis: 'Cuci mobil',
        biaya: 50000,
      );

      expect(await service.ambilPenyesuaian(kewajibanId: awal.id), isEmpty);
      expect((await kewajibanPertama()).totalJatuhTempo, 600000);
    });

    test(
      'edit Servis menyinkronkan nominal, tanggal, dan alasan Penyesuaian',
      () async {
        final catatan = await service.tambahCatatanServis(
          tanggalServis: DateTime(2026, 1, 9),
          jenis: 'Ganti oli',
          biaya: 100000,
          kewajiban: awal,
        );

        await service.editCatatanServis(
          first: catatan,
          jenis: 'Servis AC',
          biaya: 250000,
          tanggalServis: DateTime(2026, 1, 12),
          keterangan: 'AC diperbaiki',
        );

        final p = (await service.ambilPenyesuaian(kewajibanId: awal.id)).single;
        expect(p.servisId, catatan.id);
        expect(p.nominal, 250000);
        expect(p.tanggalPenyesuaian, DateTime(2026, 1, 12));
        expect(p.alasan, 'Servis: Servis AC');

        final k = await kewajibanPertama();
        expect(k.totalJatuhTempo, 850000);
        expect(k.sisa, 850000);

        final riwayat = await service.ambilRiwayatServis();
        expect(riwayat.single.jenis, 'Servis AC');
        expect(riwayat.single.keterangan, 'AC diperbaiki');
      },
    );

    test(
      'hapus Servis menghapus Penyesuaian dan menghitung ulang status Tagihan',
      () async {
        await service.catatPembayaran(
          tanggalBayar: DateTime(2026, 1, 8),
          nominal: 600000,
        );
        expect((await kewajibanPertama()).status, StatusKewajiban.lunas);

        final catatan = await service.tambahCatatanServis(
          tanggalServis: DateTime(2026, 1, 9),
          jenis: 'Ganti oli',
          biaya: 100000,
          kewajiban: awal,
        );
        expect((await kewajibanPertama()).status, StatusKewajiban.sebagian);

        await service.hapusCatatanServis(first: catatan);

        final k = await kewajibanPertama();
        expect(k.status, StatusKewajiban.lunas);
        expect(k.totalJatuhTempo, 600000);
        expect(await service.ambilPenyesuaian(kewajibanId: awal.id), isEmpty);
        expect(await service.ambilRiwayatServis(), isEmpty);
      },
    );

    test('hapus Servis tanpa tautan tidak mengubah Penyesuaian lain', () async {
      final lain = await service.tambahPenyesuaian(
        kewajiban: awal,
        tipe: TipePenyesuaian.potongan,
        nominal: 50000,
        alasan: 'Diskon',
      );
      final catatan = await service.tambahCatatanServis(
        tanggalServis: DateTime(2026, 1, 9),
        jenis: 'Cuci mobil',
        biaya: 50000,
      );

      await service.hapusCatatanServis(first: catatan);

      final list = await service.ambilPenyesuaian(kewajibanId: awal.id);
      expect(list.map((e) => e.id), [lain.id]);
    });

    test('tambahPenyesuaian menerima servisId', () async {
      final p = await service.tambahPenyesuaian(
        kewajiban: awal,
        tipe: TipePenyesuaian.biayaTambahan,
        nominal: 50000,
        alasan: 'Servis: Rem',
        servisId: 'svc-x',
      );

      expect(p.servisId, 'svc-x');
      final saved = (await service.ambilPenyesuaian(kewajibanId: awal.id))
          .single;
      expect(saved.servisId, 'svc-x');
    });

    test('edit Penyesuaian tidak menghilangkan servisId', () async {
      final p = await service.tambahPenyesuaian(
        kewajiban: awal,
        tipe: TipePenyesuaian.biayaTambahan,
        nominal: 50000,
        alasan: 'Servis: Rem',
        servisId: 'svc-x',
      );

      await service.editPenyesuaian(id: p.id, nominal: 75000);

      final saved = (await service.ambilPenyesuaian(kewajibanId: awal.id))
          .single;
      expect(saved.servisId, 'svc-x');
      expect(saved.nominal, 75000);
    });

    test(
      'ambilTautanServis memetakan Servis ke Penyesuaian dan Tagihan',
      () async {
        final servis = await service.tambahCatatanServis(
          tanggalServis: DateTime(2026, 1, 9),
          jenis: 'Ganti oli',
          biaya: 100000,
          kewajiban: awal,
        );

        final tautan = (await service.ambilTautanServis())[servis.id];

        expect(tautan, isNotNull);
        expect(tautan!.penyesuaian.servisId, servis.id);
        expect(tautan.kewajiban?.id, awal.id);
      },
    );

    test('backup memuat catatanServis dan bukti foto Servis', () async {
      final catatan = await service.tambahCatatanServis(
        tanggalServis: DateTime(2026, 1, 9),
        jenis: 'Ganti oli',
        biaya: 100000,
        buktiFoto: const ['foto-servis.jpg'],
      );

      final backup = await service.eksporBackup();
      expect(backup.catatanServis.map((e) => e.id), contains(catatan.id));
      expect(backup.buktiFoto, contains('foto-servis.jpg'));
    });

    test(
      'id Servis baru tidak bertabrakan dengan data setelah restart',
      () async {
        final repository = InMemoryKasSewaRepository();
        final tanggal = DateTime(2026, 1, 9);
        await repository.simpanCatatanServis(
          CatatanServis(
            id: 'svc_20260109_1',
            tanggalServis: tanggal,
            jenis: 'Ganti oli',
            biaya: 100000,
          ),
        );
        // Service baru = proses baru setelah restart.
        final serviceBaru = KasSewaService(
          repository: repository,
          clock: FakeClock(DateTime(2026, 1, 15)),
        );

        final baru = await serviceBaru.tambahCatatanServis(
          tanggalServis: tanggal,
          jenis: 'Servis AC',
          biaya: 50000,
        );

        expect(baru.id, 'svc_20260109_2');
        final riwayat = await serviceBaru.ambilRiwayatServis();
        expect(riwayat, hasLength(2));
        expect(
          riwayat.map((e) => e.jenis),
          containsAll(<String>['Ganti oli', 'Servis AC']),
        );
      },
    );

    test('backup lama tanpa catatanServis terbaca kosong', () {
      final backup = BackupData.fromJson({
        'versi': 1,
        'perjanjianAktif': null,
        'kewajiban': <Object?>[],
        'pembayaran': <Object?>[],
        'penyesuaian': <Object?>[],
      });

      expect(backup.catatanServis, isEmpty);
    });
  });
}
