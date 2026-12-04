import 'package:flutter/foundation.dart';

import '../../../domain/services/kassewa_service.dart';

class SetupViewModel extends ChangeNotifier {
  SetupViewModel({required KasSewaService service}) : _service = service;

  final KasSewaService _service;

  DateTime tanggalMulai = DateTime.now();
  int tarifPerPeriode = KasSewaService.tarifDefaultPerPeriode;
  String namaPemberiSewa = '';
  String identitasMobil = '';
  String catatan = '';

  bool _saving = false;
  bool get saving => _saving;

  String? _error;
  String? get error => _error;

  void setTanggalMulai(DateTime value) {
    tanggalMulai = DateTime(value.year, value.month, value.day);
    notifyListeners();
  }

  void setTarifPerPeriode(int value) {
    tarifPerPeriode = value;
    notifyListeners();
  }

  Future<bool> simpan() async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      await _service.buatPerjanjianSewa(
        tanggalMulai: tanggalMulai,
        tarifPerPeriode: tarifPerPeriode,
        namaPemberiSewa: namaPemberiSewa,
        identitasMobil: identitasMobil,
        catatan: catatan,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
