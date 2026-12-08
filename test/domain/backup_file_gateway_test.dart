import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/models/backup_sumber.dart';
import 'package:kassewa/domain/services/backup_file_gateway.dart';

class _FakeGateway implements BackupFileGateway {
  BackupSumber? picked;
  BackupData? shared;

  @override
  Future<BackupSumber?> pilihFileBackup() async => picked;

  @override
  Future<BackupData> pulihkanFoto(BackupSumber sumber) async => sumber.backup;

  @override
  Future<void> simpanBackup(BackupData backup) async {
    shared = backup;
  }
}

void main() {
  test('backup file gateway seam can be implemented', () async {
    final backup = BackupData(perjanjianAktif: null);
    final gateway = _FakeGateway()..picked = BackupSumber(backup: backup);
    final picked = await gateway.pilihFileBackup();
    expect(picked?.backup, backup);

    await gateway.simpanBackup(backup);
    expect(gateway.shared, backup);
  });
}
