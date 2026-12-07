import '../models/backup_data.dart';
import '../models/catatan_servis.dart';
import '../models/kewajiban.dart';
import '../models/pembayaran.dart';
import '../models/penyesuaian.dart';
import '../models/pengaturan_pengingat.dart';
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

  Future<List<CatatanServis>> ambilCatatanServis();
  Future<void> simpanCatatanServis(CatatanServis catatanServis);
  Future<void> hapusCatatanServis(String catatanServisId);

  // ---------- Backup / restore (replace-all) ----------
  Future<BackupData> ambilBackup();
  Future<void> gantiSemuaData(BackupData backup);

  // ---------- Pengingat notifikasi lokal ----------
  Future<PengaturanPengingat?> ambilPengaturanPengingat();
  Future<void> simpanPengaturanPengingat(PengaturanPengingat pengaturan);
}
