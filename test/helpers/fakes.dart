import 'dart:async';

import 'package:kassewa/domain/models/backup_data.dart';
import 'package:kassewa/domain/models/catatan_servis.dart';
import 'package:kassewa/domain/models/kewajiban.dart';
import 'package:kassewa/domain/models/pembayaran.dart';
import 'package:kassewa/domain/models/penyesuaian.dart';
import 'package:kassewa/domain/models/pengaturan_pengingat.dart';
import 'package:kassewa/domain/models/perjanjian_sewa.dart';
import 'package:kassewa/domain/repositories/kassewa_repository.dart';
import 'package:kassewa/domain/services/clock.dart';
import 'package:kassewa/domain/services/pengingat_scheduler.dart';

class FakeClock implements Clock {
  FakeClock(this._now);
  final DateTime _now;

  @override
  DateTime today() => DateTime(_now.year, _now.month, _now.day);
}

/// Scheduler palsu untuk menguji penjadwalan, pembatalan, dan routing
/// notifikasi pengingat tanpa platform.
class FakePengingatScheduler implements PengingatScheduler {
  final List<Kewajiban> dijadwalkan = [];
  final List<String> dibatalkan = [];
  PengaturanPengingat? pengaturanTerakhir;
  final StreamController<String> _ketukan =
      StreamController<String>.broadcast();

  StreamController<String> get ketukan => _ketukan;

  @override
  Stream<String> get ketukanPengingat => _ketukan.stream;

  @override
  Future<void> jadwalkanPengingat({
    required Kewajiban kewajiban,
    required PengaturanPengingat pengaturan,
  }) async {
    dijadwalkan.add(kewajiban);
    pengaturanTerakhir = pengaturan;
  }

  @override
  Future<void> batalkanPengingat(String kewajibanId) async {
    dibatalkan.add(kewajibanId);
  }
}

class InMemoryKasSewaRepository extends KasSewaRepository {
  PerjanjianSewa? _aktif;
  final List<Kewajiban> _kewajiban = [];
  final List<Pembayaran> _pembayaran = [];
  final List<Penyesuaian> _penyesuaian = [];
  final List<CatatanServis> _catatanServis = [];
  PengaturanPengingat? _pengaturanPengingat;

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

  @override
  Future<List<Penyesuaian>> ambilPenyesuaianUntukKewajiban(
    String kewajibanId,
  ) async {
    return _penyesuaian.where((p) => p.kewajibanId == kewajibanId).toList();
  }

  @override
  Future<List<Penyesuaian>> ambilPenyesuaianUntukPerjanjian(
    String perjanjianId,
  ) async {
    final kewajibanIds = _kewajiban
        .where((k) => k.perjanjianId == perjanjianId)
        .map((k) => k.id)
        .toSet();
    return _penyesuaian
        .where((p) => kewajibanIds.contains(p.kewajibanId))
        .toList();
  }

  @override
  Future<void> simpanPenyesuaian(Penyesuaian penyesuaian) async {
    _penyesuaian.removeWhere((e) => e.id == penyesuaian.id);
    _penyesuaian.add(penyesuaian);
  }

  @override
  Future<void> hapusPenyesuaian(String penyesuaianId) async {
    _penyesuaian.removeWhere((e) => e.id == penyesuaianId);
  }

  @override
  Future<List<CatatanServis>> ambilCatatanServis() async {
    return List<CatatanServis>.from(_catatanServis);
  }

  @override
  Future<void> simpanCatatanServis(CatatanServis catatanServis) async {
    _catatanServis.removeWhere((e) => e.id == catatanServis.id);
    _catatanServis.add(catatanServis);
  }

  @override
  Future<void> hapusCatatanServis(String catatanServisId) async {
    _catatanServis.removeWhere((e) => e.id == catatanServisId);
  }

  @override
  Future<PengaturanPengingat?> ambilPengaturanPengingat() async =>
      _pengaturanPengingat;

  @override
  Future<void> simpanPengaturanPengingat(PengaturanPengingat pengaturan) async {
    _pengaturanPengingat = pengaturan;
  }

  @override
  Future<BackupData> ambilBackup() async {
    final bukti = <String>{};
    for (final p in _pembayaran) {
      bukti.addAll(p.buktiFoto);
    }
    for (final a in _penyesuaian) {
      bukti.addAll(a.buktiFoto);
    }
    for (final c in _catatanServis) {
      bukti.addAll(c.buktiFoto);
    }
    return BackupData(
      perjanjianAktif: _aktif,
      kewajiban: List<Kewajiban>.from(_kewajiban),
      pembayaran: List<Pembayaran>.from(_pembayaran),
      penyesuaian: List<Penyesuaian>.from(_penyesuaian),
      catatanServis: List<CatatanServis>.from(_catatanServis),
      buktiFoto: bukti.toList(),
      pengaturanPengingat: _pengaturanPengingat,
    );
  }

  @override
  Future<void> gantiSemuaData(BackupData backup) async {
    // Validate full payload before mutating (fail-safe).
    final perjanjian = backup.perjanjianAktif;
    final kewajiban = backup.kewajiban;
    final pembayaran = backup.pembayaran;
    final penyesuaian = backup.penyesuaian;
    final catatanServis = backup.catatanServis;

    _aktif = perjanjian;
    _kewajiban
      ..clear()
      ..addAll(kewajiban);
    _pembayaran
      ..clear()
      ..addAll(pembayaran);
    _penyesuaian
      ..clear()
      ..addAll(penyesuaian);
    _catatanServis
      ..clear()
      ..addAll(catatanServis);
    _pengaturanPengingat = backup.pengaturanPengingat;
  }
}
