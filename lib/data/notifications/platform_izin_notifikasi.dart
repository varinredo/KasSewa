import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../domain/services/izin_notifikasi.dart';

/// Adapter platform izin notifikasi memakai `flutter_local_notifications`.
class PlatformIzinNotifikasi implements IzinNotifikasiGateway {
  PlatformIzinNotifikasi({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<StatusIzinNotifikasi> minta() async {
    final android = _android;
    if (android == null) return StatusIzinNotifikasi.diizinkan;
    try {
      final granted = await android.requestNotificationsPermission() ?? true;
      if (granted) return StatusIzinNotifikasi.diizinkan;
      final enabled = await android.areNotificationsEnabled() ?? false;
      // Bila notifikasi tetap mati setelah permintaan, pengguna hanya bisa
      // mengaktifkannya lewat pengaturan sistem.
      return enabled
          ? StatusIzinNotifikasi.ditolak
          : StatusIzinNotifikasi.ditolakPermanen;
    } catch (_) {
      return StatusIzinNotifikasi.ditolak;
    }
  }

  @override
  Future<void> bukaPengaturanSistem() async {
    try {
      await _android?.openAppNotificationSettings();
    } catch (_) {
      // Tidak ada platform/aktivitas yang bisa dibuka.
    }
  }
}
