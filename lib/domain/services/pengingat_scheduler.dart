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
}

// Alias umum (tanpa spekulasi API domain) untuk kompatibilitas penamaan.
typedef NotifikasiScheduler = PengingatScheduler;
typedef ReminderScheduler = PengingatScheduler;
typedef NotificationScheduler = PengingatScheduler;
