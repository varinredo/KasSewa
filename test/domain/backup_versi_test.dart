import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/models/dashboard_state.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';
import 'package:kassewa/domain/services/kassewa_service.dart';

import '../helpers/fakes.dart';

class _SpyBackupRepository extends InMemoryKasSewaRepository {
  BackupData? backupTerakhir;

  @override
  Future<void> gantiSemuaData(BackupData backup) async {
    backupTerakhir = backup;
    await super.gantiSemuaData(backup);
  }
}

Matcher _argumentError(String pesan) =>
    throwsA(isA<ArgumentError>().having((e) => e.message, 'pesan', pesan));

void main() {
  group('versi BackupData', () {
    test('migrasi menolak versi lebih baru dan menyebut versinya', () {
      final backup = BackupData(versi: 2);

      expect(
        backup.migrasikan,
        _argumentError('Backup versi 2 lebih baru dari aplikasi.'),
      );
    });

    test('migrasi menaikkan versi lama ke versi terbaru', () {
      final hasil = BackupData(
        versi: 0,
        perjanjianAktif: PerjanjianSewa(
          id: 'p1',
          tanggalMulai: DateTime(2026, 1, 1),
          tarifPerPeriode: 600000,
        ),
      ).migrasikan();

      expect(hasil.versi, BackupData.versiTerbaru);
      expect(hasil.perjanjianAktif?.id, 'p1');
    });

    test('versi tidak dikenal ditolak saat parsing', () {
      expect(
        () => BackupData.fromJson({'versi': 'dua'}),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('KasSewaService versi backup', () {
    late _SpyBackupRepository repository;
    late KasSewaService service;

    setUp(() async {
      repository = _SpyBackupRepository();
      service = KasSewaService(
        repository: repository,
        clock: FakeClock(DateTime(2026, 1, 15)),
      );
      await service.buatPerjanjianSewa(
        tanggalMulai: DateTime(2026, 1, 1),
        tarifPerPeriode: 600000,
      );
    });

    test('ekspor menulis versi terbaru', () async {
      final backup = await service.eksporBackup();

      expect(backup.versi, BackupData.versiTerbaru);
    });

    test('impor versi lebih baru ditolak tanpa mengganti data', () async {
      final backup = BackupData.fromJson({
        'versi': 2,
        'perjanjianAktif': {
          'id': 'baru',
          'tanggalMulai': '2026-02-01',
          'tarifPerPeriode': 1,
          'aktif': true,
          'perubahanTarif': <Object?>[],
        },
      });

      await expectLater(
        service.imporBackup(backup),
        _argumentError('Backup versi 2 lebih baru dari aplikasi.'),
      );

      expect(repository.backupTerakhir, isNull);
      final dashboard = await service.lihatDashboard() as DashboardAktif;
      expect(dashboard.perjanjian.tarifPerPeriode, 600000);
    });

    test('impor versi lama dimigrasikan sebelum disimpan', () async {
      final lama = BackupData.fromJson({
        'versi': 0,
        'perjanjianAktif': {
          'id': 'lama',
          'tanggalMulai': '2026-02-01',
          'tarifPerPeriode': 700000,
          'aktif': true,
          'perubahanTarif': <Object?>[],
        },
        'kewajiban': <Object?>[],
        'pembayaran': <Object?>[],
        'penyesuaian': <Object?>[],
      });

      await service.imporBackup(lama);

      expect(repository.backupTerakhir?.versi, BackupData.versiTerbaru);
      expect(repository.backupTerakhir?.perjanjianAktif?.id, 'lama');
    });
  });
}
