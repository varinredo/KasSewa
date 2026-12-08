import '../models/kewajiban.dart';
import '../models/pengaturan_pengingat.dart';

/// Seam for platform concerns around scheduling local reminder notifications.
/// Implementations are thin adapters.
abstract class PengingatScheduler {
  Future<void> jadwalkanPengingat({
    required Kewajiban kewajiban,
    required PengaturanPengingat pengaturan,
  });

  Future<void> batalkanPengingat(String kewajibanId);

  /// Id Kewajiban dari notifikasi pengingat yang diketuk pengguna.
  ///
  /// Default kosong agar implementasi yang tidak mendukung interaksi notifikasi
  /// (mis. fake di test) tetap valid.
  Stream<String> get ketukanPengingat => const Stream.empty();
}
