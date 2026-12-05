import '../models/kewajiban.dart';
import '../models/pembayaran.dart';
import '../models/perjanjian_sewa.dart';

abstract class KasSewaRepository {
  Future<PerjanjianSewa?> ambilPerjanjianAktif();
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian);
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(String perjanjianId);
  Future<void> simpanKewajiban(List<Kewajiban> kewajiban);
  Future<List<Pembayaran>> ambilPembayaranUntukPerjanjian(String perjanjianId);
  Future<void> simpanPembayaran(Pembayaran pembayaran);
  Future<void> hapusPembayaran(String pembayaranId);

  Future<void> hapusPembayaranById(String pembayaranId) =>
      hapusPembayaran(pembayaranId);
  Future<void> deletePembayaran(String pembayaranId) =>
      hapusPembayaran(pembayaranId);
  Future<void> removePembayaran(String pembayaranId) =>
      hapusPembayaran(pembayaranId);
}
