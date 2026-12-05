import '../models/backup_data.dart';

/// Seam for platform concerns around backup files (picker/share).
/// Implementations are thin adapters.
abstract class BackupFileGateway {
  Future<String?> pilihFileBackup();
  Future<void> bagikanBackup(BackupData backup);
}
