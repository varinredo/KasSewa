import '../models/kewajiban.dart';
import '../models/perjanjian_sewa.dart';

abstract class KasSewaRepository {
  Future<PerjanjianSewa?> ambilPerjanjianAktif();
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian);
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(String perjanjianId);
  Future<void> simpanKewajiban(List<Kewajiban> kewajiban);
}
