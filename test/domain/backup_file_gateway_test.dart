import 'package:flutter_test/flutter_test.dart';
import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/services/backup_file_gateway.dart';

class _FakeGateway implements BackupFileGateway {
  String? picked;
  BackupData? shared;

  @override
  Future<String?> pilihFileBackup() async => picked;

  @override
  Future<void> bagikanBackup(BackupData backup) async {
    shared = backup;
  }
}

void main() {
  test('backup file gateway seam can be implemented', () async {
    final gateway = _FakeGateway()..picked = 'backup.json';
    final picked = await gateway.pilihFileBackup();
    expect(picked, 'backup.json');

    final backup = BackupData(perjanjianAktif: null);
    await gateway.bagikanBackup(backup);
    expect(gateway.shared, backup);
  });
}
