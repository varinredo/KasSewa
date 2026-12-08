import 'package:flutter/foundation.dart';

import '../../../domain/models/dashboard_state.dart';
import '../../../domain/models/kewajiban.dart';
import '../../../domain/models/pengaturan_pengingat.dart';
import '../../../domain/models/perjanjian_sewa.dart';
import '../../../domain/services/kassewa_service.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required KasSewaService service}) : _service = service;

  final KasSewaService _service;

  PerjanjianSewa? _perjanjian;
  PerjanjianSewa? get perjanjian => _perjanjian;

  PengaturanPengingat? _pengaturan;
  PengaturanPengingat? get pengaturan => _pengaturan;

  bool _loading = true;
  bool get loading => _loading;

  String? _loadError;
  String? get loadError => _loadError;

  bool get perjanjianAktif => _perjanjian?.aktif ?? false;

  DateTime get hariIni => _service.clock.today();

  Future<void> muat({bool tampilkanLoading = true}) async {
    if (tampilkanLoading) {
      _loading = true;
    }
    _loadError = null;
    notifyListeners();
    try {
      final dashboard = await _service.lihatDashboard();
      _perjanjian = switch (dashboard) {
        DashboardAktif(:final perjanjian) => perjanjian,
        DashboardNonaktif(:final perjanjian) => perjanjian,
        DashboardButuhSetup() => null,
      };
      _pengaturan = await _service.ambilPengaturanPengingat();
    } catch (e) {
      _loadError = _pesanRamah(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<Kewajiban>> ambilKewajiban() => _service.ambilKewajiban();

  Future<String?> editPerjanjian({
    String? namaPemberiSewa,
    String? identitasMobil,
    String? catatan,
  }) async {
    try {
      await _service.editPerjanjianSewa(
        namaPemberiSewa: namaPemberiSewa,
        identitasMobil: identitasMobil,
        catatan: catatan,
      );
      await muat(tampilkanLoading: false);
      return null;
    } catch (e) {
      return _pesanRamah(e);
    }
  }

  Future<String?> ubahTarif({
    required int tarifBaru,
    required DateTime tanggalBerlaku,
  }) async {
    try {
      await _service.ubahTarif(
        tarifBaru: tarifBaru,
        tanggalBerlaku: tanggalBerlaku,
      );
      await muat(tampilkanLoading: false);
      return null;
    } catch (e) {
      return _pesanRamah(e);
    }
  }

  Future<String?> nonaktifkanPerjanjianSewa({
    required DateTime tanggalBerakhir,
  }) async {
    try {
      await _service.nonaktifkanPerjanjianSewa(
        tanggalBerakhir: tanggalBerakhir,
      );
      await muat(tampilkanLoading: false);
      return null;
    } catch (e) {
      return _pesanRamah(e);
    }
  }

  Future<String?> aturPengingat({bool? aktif, int? jam, int? menit}) async {
    try {
      final p = await _service.aturPengingat(
        aktif: aktif,
        jam: jam,
        menit: menit,
      );
      _pengaturan = p;
      notifyListeners();
      return null;
    } catch (e) {
      return _pesanRamah(e);
    }
  }

  static String _pesanRamah(Object error) {
    if (error is ArgumentError) {
      final message = error.message;
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
      return 'Data tidak valid.';
    }
    if (error is StateError) {
      return error.message;
    }
    return 'Gagal memproses permintaan. Coba lagi.';
  }
}
