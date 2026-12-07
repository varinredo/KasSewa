import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/data/repositories/file_kassewa_repository.dart';
import 'package:kassewa/domain/models/catatan_servis.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/models/pengaturan_pengingat.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';

void main() {
  late Directory tempDir;
  late FileKasSewaRepository repo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('kassewa_repo_test_');
    repo = FileKasSewaRepository(filePath: '${tempDir.path}/data.json');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('round-trips domain data through file storage', () async {
    final perjanjian = PerjanjianSewa(
      id: 'p1',
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
      aktif: true,
    );
    await repo.simpanPerjanjian(perjanjian);

    final kewajiban = Kewajiban(
      id: 'k1',
      perjanjianId: 'p1',
      nomorPeriode: 1,
      periodeMulai: DateTime(2026, 1, 1),
      periodeSelesai: DateTime(2026, 1, 7),
      jatuhTempo: DateTime(2026, 1, 7),
      nominalPokok: 600000,
      totalPenyesuaian: 0,
      totalJatuhTempo: 600000,
      totalDialokasikan: 0,
      sisa: 600000,
      status: StatusKewajiban.belumBayar,
    );
    await repo.simpanKewajiban([kewajiban]);

    final pembayaran = Pembayaran(
      id: 'pay1',
      perjanjianId: 'p1',
      tanggalBayar: DateTime(2026, 1, 7),
      nominal: 300000,
      alokasi: const [],
    );
    await repo.simpanPembayaran(pembayaran);

    final penyesuaian = Penyesuaian(
      id: 'adj1',
      kewajibanId: 'k1',
      perjanjianId: 'p1',
      tipe: TipePenyesuaian.potongan,
      nominal: 50000,
      alasan: 'libur',
      tanggalPenyesuaian: DateTime(2026, 1, 5),
    );
    await repo.simpanPenyesuaian(penyesuaian);

    await repo.simpanPengaturanPengingat(
      const PengaturanPengingat(aktif: false, jam: 9, menit: 15),
    );

    // Reload from disk.
    final repo2 = FileKasSewaRepository(filePath: '${tempDir.path}/data.json');
    expect((await repo2.ambilPerjanjianAktif())?.id, 'p1');
    expect((await repo2.ambilKewajibanUntukPerjanjian('p1')).length, 1);
    expect((await repo2.ambilPembayaranUntukPerjanjian('p1')).length, 1);
    expect((await repo2.ambilPenyesuaianUntukKewajiban('k1')).length, 1);
    final pengaturan = await repo2.ambilPengaturanPengingat();
    expect(pengaturan?.aktif, isFalse);
    expect(pengaturan?.jam, 9);
    expect(pengaturan?.menit, 15);
  });

  test('round-trips CatatanServis through file storage', () async {
    final catatan = CatatanServis(
      id: 'svc1',
      tanggalServis: DateTime(2026, 2, 1),
      jenis: 'Ganti oli',
      biaya: 350000,
      keterangan: 'Oli mesin',
      buktiFoto: const ['foto-oli.jpg'],
    );
    await repo.simpanCatatanServis(catatan);

    final repo2 = FileKasSewaRepository(filePath: '${tempDir.path}/data.json');
    final list = await repo2.ambilCatatanServis();
    expect(list, hasLength(1));
    expect(list.single.id, 'svc1');
    expect(list.single.tanggalServis, DateTime(2026, 2, 1));
    expect(list.single.jenis, 'Ganti oli');
    expect(list.single.biaya, 350000);
    expect(list.single.keterangan, 'Oli mesin');
    expect(list.single.buktiFoto, ['foto-oli.jpg']);

    await repo2.hapusCatatanServis('svc1');
    expect(await repo2.ambilCatatanServis(), isEmpty);
  });

  test('round-trips Penyesuaian.servisId through file storage', () async {
    final penyesuaian = Penyesuaian(
      id: 'adj-servis',
      kewajibanId: 'k1',
      perjanjianId: 'p1',
      servisId: 'svc1',
      tipe: TipePenyesuaian.biayaTambahan,
      nominal: 350000,
      alasan: 'Servis: Ganti oli',
      tanggalPenyesuaian: DateTime(2026, 2, 1),
    );
    await repo.simpanPenyesuaian(penyesuaian);

    final repo2 = FileKasSewaRepository(filePath: '${tempDir.path}/data.json');
    final list = await repo2.ambilPenyesuaianUntukKewajiban('k1');
    expect(list.single.servisId, 'svc1');
  });

  test('reads legacy Penyesuaian without servisId as null', () async {
    await File('${tempDir.path}/data.json').writeAsString('''
{
  "penyesuaian": [
    {
      "id": "adj1",
      "kewajibanId": "k1",
      "tipe": "potongan",
      "nominal": 50000,
      "alasan": "libur",
      "tanggalPenyesuaian": "2026-01-05"
    }
  ]
}
''');

    final list = await repo.ambilPenyesuaianUntukKewajiban('k1');
    expect(list, hasLength(1));
    expect(list.single.servisId, isNull);
  });

  test('backup round-trip memuat catatanServis dan bukti fotonya', () async {
    await repo.simpanCatatanServis(
      CatatanServis(
        id: 'svc1',
        tanggalServis: DateTime(2026, 2, 1),
        jenis: 'Ganti oli',
        biaya: 350000,
        buktiFoto: const ['servis-oli.jpg'],
      ),
    );

    final backup = await repo.ambilBackup();
    expect(backup.catatanServis.single.id, 'svc1');
    expect(backup.buktiFoto, contains('servis-oli.jpg'));

    final targetRepo = FileKasSewaRepository(
      filePath: '${tempDir.path}/restore-servis.json',
    );
    await targetRepo.gantiSemuaData(backup);
    final restored = await targetRepo.ambilCatatanServis();
    expect(restored.single.id, 'svc1');
    expect(restored.single.buktiFoto, ['servis-oli.jpg']);
  });

  test('backup replace-all restores all data including pengaturan', () async {
    final perjanjian = PerjanjianSewa(
      id: 'p1',
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
      aktif: true,
    );
    await repo.simpanPerjanjian(perjanjian);
    await repo.simpanPengaturanPengingat(
      const PengaturanPengingat(aktif: true, jam: 8, menit: 0),
    );

    final backup = await repo.ambilBackup();

    // Write to a second file and restore.
    final targetPath = '${tempDir.path}/restore.json';
    final targetRepo = FileKasSewaRepository(filePath: targetPath);
    await targetRepo.gantiSemuaData(backup);

    final restored = await targetRepo.ambilPerjanjianAktif();
    expect(restored?.id, 'p1');
    final restoredPengaturan = await targetRepo.ambilPengaturanPengingat();
    expect(restoredPengaturan?.jam, 8);
  });
}
