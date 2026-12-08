/// Seam UI untuk mengambil dan menghapus foto bukti.
///
/// Implementasi platform berada di
/// `lib/data/foto/file_foto_bukti_gateway.dart`; test memakai fake.
enum SumberFoto { kamera, galeri }

abstract interface class FotoBuktiGateway {
  /// Mengambil foto dari [sumber], memprosesnya (resize 1600 px, JPEG 80,
  /// strip EXIF), menyimpannya, lalu mengembalikan path. Null bila pengguna
  /// membatalkan.
  Future<String?> ambil(SumberFoto sumber);

  /// Menghapus file foto di [path].
  Future<void> hapus(String path);

  /// Membersihkan file foto di folder aplikasi yang tidak dirujuk oleh
  /// [referenced] (set path absolut).
  Future<void> bersihkanTidakTerpakai(Set<String> referenced);
}
