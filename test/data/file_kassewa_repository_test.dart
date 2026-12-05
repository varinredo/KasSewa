import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/data/repositories/file_kassewa_repository.dart';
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
