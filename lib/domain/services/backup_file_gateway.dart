import '../models/backup_data.dart';
import '../models/backup_sumber.dart';

/// Seam for platform concerns around backup files (picker/share).
/// Implementations are thin adapters.
abstract class BackupFileGateway {
  Future<BackupSumber?> pilihFileBackup();
  Future<BackupData> pulihkanFoto(BackupSumber sumber);
  Future<void> simpanBackup(BackupData backup);
}
