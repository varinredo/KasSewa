import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';
import 'package:kassewa/domain/repositories/kassewa_repository.dart';
import 'package:kassewa/domain/services/clock.dart';

class FakeClock implements Clock {
  FakeClock(this._now);
  final DateTime _now;

  @override
  DateTime today() => DateTime(_now.year, _now.month, _now.day);
}

class InMemoryKasSewaRepository extends KasSewaRepository {
  PerjanjianSewa? _aktif;
  final List<Kewajiban> _kewajiban = [];
  final List<Pembayaran> _pembayaran = [];

  @override
  Future<PerjanjianSewa?> ambilPerjanjianAktif() async => _aktif;

  @override
  Future<void> simpanPerjanjian(PerjanjianSewa perjanjian) async {
    _aktif = perjanjian;
  }

  @override
  Future<List<Kewajiban>> ambilKewajibanUntukPerjanjian(
    String perjanjianId,
  ) async {
    return _kewajiban.where((k) => k.perjanjianId == perjanjianId).toList();
  }

  @override
  Future<void> simpanKewajiban(List<Kewajiban> kewajiban) async {
    for (final k in kewajiban) {
      _kewajiban.removeWhere((e) => e.id == k.id);
      _kewajiban.add(k);
    }
  }

  @override
  Future<List<Pembayaran>> ambilPembayaranUntukPerjanjian(
    String perjanjianId,
  ) async {
    return _pembayaran.where((p) => p.perjanjianId == perjanjianId).toList();
  }

  @override
  Future<void> simpanPembayaran(Pembayaran pembayaran) async {
    _pembayaran.removeWhere((e) => e.id == pembayaran.id);
    _pembayaran.add(pembayaran);
  }

  @override
  Future<void> hapusPembayaran(String pembayaranId) async {
    _pembayaran.removeWhere((e) => e.id == pembayaranId);
  }
}
