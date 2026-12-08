/// Pesan error domain yang ramah untuk UI (DESIGN.md CPY-19, SCR-55).
///
/// Detail teknis tetap hanya untuk debug; pengguna mendapat apa yang gagal
/// dan apa yang bisa dilakukan.
String pesanRamah(Object error) {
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
  if (error is FormatException) {
    return 'File backup tidak valid.';
  }
  return 'Gagal memproses permintaan. Coba lagi.';
}
