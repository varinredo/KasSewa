import 'package:flutter/foundation.dart';

import '../../../domain/models/pengaturan_pengingat.dart';
import '../../../domain/services/clock.dart';
import '../../../domain/services/kassewa_service.dart';

/// State alur onboarding tiga langkah: Sewa, Tarif, Pengingat
/// (DESIGN.md §6.1).
class SetupViewModel extends ChangeNotifier {
  SetupViewModel({required KasSewaService service, Clock? clock})
    : _service = service,
      _clock = clock ?? const SystemClock();

  final KasSewaService _service;
  final Clock _clock;

  static const int jumlahLangkah = 3;

  int _langkah = 0;
  int get langkah => _langkah;

  DateTime? _tanggalMulai;
  DateTime? get tanggalMulai => _tanggalMulai;

  int _tarifPerPeriode = KasSewaService.tarifDefaultPerPeriode;
  int get tarifPerPeriode => _tarifPerPeriode;

  String _identitasMobil = '';
  String get identitasMobil => _identitasMobil;

  String _namaPemberiSewa = '';
  String get namaPemberiSewa => _namaPemberiSewa;

  bool _pengingatAktif = true;
  bool get pengingatAktif => _pengingatAktif;

  int _jamPengingat = PengaturanPengingat.jamDefault;
  int get jamPengingat => _jamPengingat;

  int _menitPengingat = PengaturanPengingat.menitDefault;
  int get menitPengingat => _menitPengingat;

  String? _errorTanggal;
  String? get errorTanggal => _errorTanggal;

  String? _errorTarif;
  String? get errorTarif => _errorTarif;

  String? _pesanIzin;
  String? get pesanIzin => _pesanIzin;

  String? _errorSimpan;
  String? get errorSimpan => _errorSimpan;

  bool _saving = false;
  bool get saving => _saving;

  DateTime get hariIni => _clock.today();

  /// Error yang sedang ditampilkan di atas CTA.
  String? get pesanError =>
      _errorTanggal ?? _errorTarif ?? _pesanIzin ?? _errorSimpan;

  /// Jumlah Periode yang akan langsung terbentuk bila tanggal mulai lampau
  /// (SCR-61). Nol bila tanggal mulai hari ini atau belum diisi.
  int get jumlahPeriodeCatchUp {
    final mulai = _tanggalMulai;
    if (mulai == null || !mulai.isBefore(hariIni)) return 0;
    final selisihHari = hariIni.difference(mulai).inDays;
    return selisihHari ~/ KasSewaService.panjangPeriodeHari + 1;
  }

  int get totalCatchUp => jumlahPeriodeCatchUp * _tarifPerPeriode;

  /// Tanggal akhir Periode pertama (7 hari sejak tanggal mulai).
  DateTime? get akhirPeriodePertama {
    final mulai = _tanggalMulai;
    if (mulai == null) return null;
    return mulai.add(
      const Duration(days: KasSewaService.panjangPeriodeHari - 1),
    );
  }

  /// Apakah ada isian yang akan hilang bila alur dibuang (SCR-59).
  bool get adaPerubahan =>
      _langkah > 0 ||
      _tanggalMulai != null ||
      _tarifPerPeriode != KasSewaService.tarifDefaultPerPeriode ||
      _identitasMobil.isNotEmpty ||
      _namaPemberiSewa.isNotEmpty ||
      !_pengingatAktif;

  void setTanggalMulai(DateTime? value) {
    _tanggalMulai = value == null
        ? null
        : DateTime(value.year, value.month, value.day);
    _errorTanggal = null;
    notifyListeners();
  }

  void setTarifPerPeriode(int value) {
    _tarifPerPeriode = value;
    _errorTarif = null;
    notifyListeners();
  }

  void setIdentitasMobil(String value) {
    _identitasMobil = value;
    notifyListeners();
  }

  void setNamaPemberiSewa(String value) {
    _namaPemberiSewa = value;
    notifyListeners();
  }

  void setPengingatAktif(bool value) {
    _pengingatAktif = value;
    if (value) _pesanIzin = null;
    notifyListeners();
  }

  void setJamPengingat(int jam, int menit) {
    _jamPengingat = jam;
    _menitPengingat = menit;
    notifyListeners();
  }

  /// `Lewati` di langkah 3: matikan pengingat (SCR-02).
  void lewatiPengingat() {
    _pengingatAktif = false;
    _pesanIzin = null;
    notifyListeners();
  }

  /// Izin notifikasi ditolak: pesan inline dan pengingat nonaktif (SCR-03).
  void catatIzinDitolak() {
    _pengingatAktif = false;
    _pesanIzin = 'Izin notifikasi ditolak. Pengingat dinonaktifkan.';
    notifyListeners();
  }

  /// Validasi langkah saat ini lalu maju. Mengembalikan `false` bila invalid.
  bool lanjut() {
    if (_langkah == 0 && !_validasiTanggal()) return false;
    if (_langkah == 1 && !_validasiTarif()) return false;
    if (_langkah < jumlahLangkah - 1) {
      _langkah += 1;
      _errorTanggal = null;
      _errorTarif = null;
      _errorSimpan = null;
      notifyListeners();
    }
    return true;
  }

  bool _validasiTanggal() {
    final tanggal = _tanggalMulai;
    if (tanggal == null) {
      _errorTanggal = 'Tanggal mulai wajib diisi.';
      notifyListeners();
      return false;
    }
    if (tanggal.isAfter(hariIni)) {
      _errorTanggal = 'Tanggal mulai tidak boleh di masa depan.';
      notifyListeners();
      return false;
    }
    _errorTanggal = null;
    return true;
  }

  bool _validasiTarif() {
    if (_tarifPerPeriode <= 0) {
      _errorTarif = 'Tarif harus lebih dari 0.';
      notifyListeners();
      return false;
    }
    _errorTarif = null;
    return true;
  }

  /// Membuat Sewa dan menyimpan pengaturan pengingat. Tidak ada data yang
  /// tersimpan sebelum langkah ini (SCR-59).
  Future<bool> simpan() async {
    if (_saving) return false;
    final tanggalValid = _validasiTanggal();
    final tarifValid = _validasiTarif();
    if (!tanggalValid || !tarifValid) return false;

    _saving = true;
    _errorSimpan = null;
    notifyListeners();
    try {
      await _service.aturPengingat(
        aktif: _pengingatAktif,
        jam: _jamPengingat,
        menit: _menitPengingat,
      );
      await _service.buatPerjanjianSewa(
        tanggalMulai: _tanggalMulai!,
        tarifPerPeriode: _tarifPerPeriode,
        namaPemberiSewa: _namaPemberiSewa,
        identitasMobil: _identitasMobil,
      );
      return true;
    } catch (e) {
      _errorSimpan = _pesanRamah(e);
      return false;
    } finally {
      _saving = false;
      notifyListeners();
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
    return 'Gagal menyimpan Sewa. Coba lagi.';
  }
}
