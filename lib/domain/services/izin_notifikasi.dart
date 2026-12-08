/// Status izin notifikasi yang menentukan UX pengingat (SCR-45).
enum StatusIzinNotifikasi { diizinkan, ditolak, ditolakPermanen }

/// Seam platform untuk izin notifikasi dan pengaturan sistem.
///
/// Implementasi adapter tipis berada di `lib/data/notifications/`; UI hanya
/// memakai kontrak domain ini.
abstract class IzinNotifikasiGateway {
  /// Meminta izin notifikasi. Mengembalikan status setelah permintaan.
  Future<StatusIzinNotifikasi> minta();

  /// Membuka pengaturan notifikasi aplikasi di sistem.
  Future<void> bukaPengaturanSistem();
}

/// Implementasi netral untuk lingkungan tanpa platform notifikasi.
///
/// Dipakai sebagai default saat tidak ada adapter yang dipasang, mis. pada
/// widget test yang tidak menguji izin.
class IzinNotifikasiDiizinkan implements IzinNotifikasiGateway {
  const IzinNotifikasiDiizinkan();

  @override
  Future<StatusIzinNotifikasi> minta() async => StatusIzinNotifikasi.diizinkan;

  @override
  Future<void> bukaPengaturanSistem() async {}
}
