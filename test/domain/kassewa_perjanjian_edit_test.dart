import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

void main() {
  group('Edit Sewa', () {
    test('mengubah identitas mobil, pemberi sewa, dan catatan saja', () async {
      final repo = InMemoryKasSewaRepository();
      final service = KasSewaService(
        repository: repo,
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      final awal = await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
        namaPemberiSewa: 'Budi',
        identitasMobil: 'B1234CD',
        catatan: 'Catatan lama',
      );

      final hasil = await service.editPerjanjianSewa(
        namaPemberiSewa: 'Sari',
        identitasMobil: 'D9876EF',
        catatan: 'Catatan baru',
      );

      expect(hasil.id, awal.id);
      expect(hasil.namaPemberiSewa, 'Sari');
      expect(hasil.identitasMobil, 'D9876EF');
      expect(hasil.catatan, 'Catatan baru');
      // Tanggal mulai dan tarif tidak berubah dari dialog Edit Sewa.
      expect(hasil.tanggalMulai, awal.tanggalMulai);
      expect(hasil.tarifPerPeriode, awal.tarifPerPeriode);
      expect(hasil.aktif, isTrue);
      expect(hasil.perubahanTarif, hasLength(1));

      final tersimpan = await repo.ambilPerjanjianAktif();
      expect(tersimpan?.namaPemberiSewa, 'Sari');
      expect(tersimpan?.identitasMobil, 'D9876EF');
      expect(tersimpan?.catatan, 'Catatan baru');
    });

    test('nilai kosong mengosongkan field opsional', () async {
      final repo = InMemoryKasSewaRepository();
      final service = KasSewaService(
        repository: repo,
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
        namaPemberiSewa: 'Budi',
        identitasMobil: 'B1234CD',
        catatan: 'Catatan',
      );

      final hasil = await service.editPerjanjianSewa(
        namaPemberiSewa: '  ',
        identitasMobil: '',
        catatan: '',
      );

      expect(hasil.namaPemberiSewa, isNull);
      expect(hasil.identitasMobil, isNull);
      expect(hasil.catatan, isNull);
    });

    test('menolak bila belum ada Perjanjian Sewa', () async {
      final service = KasSewaService(
        repository: InMemoryKasSewaRepository(),
        clock: FakeClock(DateTime(2026, 1, 15)),
      );

      expect(
        () => service.editPerjanjianSewa(namaPemberiSewa: 'Sari'),
        throwsStateError,
      );
    });
  });
}
