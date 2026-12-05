import '../models/backup_data.dart';
import '../models/kewajiban.dart';
import '../models/pembayaran.dart';
import '../models/penyesuaian.dart';
import '../models/perjanjian_sewa.dart';

abstract class KasSewaRepository {
  Future<PerjanjianSewa?> ambilPerjanjianAktif();
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian);
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(String perjanjianId);
  Future<void> simpanKewajiban(List<Kewajiban> kewajiban);
  Future<List<Pembayaran>> ambilPembayaranUntukPerjanjian(String perjanjianId);
  Future<void> simpanPembayaran(Pembayaran pembayaran);
  Future<void> hapusPembayaran(String pembayaranId);

  Future<List<Penyesuaian>> ambilPenyesuaianUntukKewajiban(String kewajibanId);
  Future<List<Penyesuaian>> ambilPenyesuaianUntukPerjanjian(
    String perjanjianId,
  );
  Future<void> simpanPenyesuaian(Penyesuaian penyesuaian);
  Future<void> hapusPenyesuaian(String penyesuaianId);

  // ---------- Backup / restore (replace-all) ----------
  Future<BackupData> ambilBackup();
  Future<void> gantiSemuaData(BackupData backup);

  // Aliases (typed, non-speculative convenience) for adapter seams.
  Future<BackupData> ambilSemuaData() => ambilBackup();
  Future<void> imporBackup(BackupData backup) => gantiSemuaData(backup);
  Future<void> restoreBackup(BackupData backup) => gantiSemuaData(backup);
  Future<void> simpanBackup(BackupData backup) => gantiSemuaData(backup);
  Future<void> pulihkanBackup(BackupData backup) => gantiSemuaData(backup);
}
