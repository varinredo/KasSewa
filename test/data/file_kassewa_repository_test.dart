import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/data/repositories/file_kassewa_repository.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';

void main() {
  test('simpan dan baca Perjanjian Sewa + Kewajiban dari file JSON', () async {
    final dir = await Directory.systemTemp.createTemp('kassewa_test_');
    addTearDown(() => dir.delete(recursive: true));
    final repo = FileKasSewaRepository(filePath: '${dir.path}/data.json');

    final perjanjian = PerjanjianSewa(
      id: 'ps_20260101',
      tanggalMulai: DateTime(2026, 1, 1),
      tarifPerPeriode: 600000,
      namaPemberiSewa: 'Pak Budi',
      identitasMobil: 'B 1234 CD',
      catatan: 'catatan',
      aktif: true,
    );
    await repo.simpanPerjanjian(perjanjian);

    final kewajiban = Kewajiban(
      id: 'ps_20260101_p1',
      perjanjianId: 'ps_20260101',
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

    final repo2 = FileKasSewaRepository(filePath: '${dir.path}/data.json');
    final loadedPerjanjian = await repo2.ambilPerjanjianAktif();
    final loadedKewajiban = await repo2.ambilKewajibanUntukPerjanjian(
      'ps_20260101',
    );

    expect(loadedPerjanjian?.id, 'ps_20260101');
    expect(loadedPerjanjian?.namaPemberiSewa, 'Pak Budi');
    expect(loadedPerjanjian?.tarifPerPeriode, 600000);
    expect(loadedKewajiban.single.status, StatusKewajiban.belumBayar);
    expect(loadedKewajiban.single.sisa, 600000);
  });
}
