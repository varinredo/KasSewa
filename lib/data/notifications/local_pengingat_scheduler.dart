import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/kewajiban.dart';
import '../../domain/models/pengaturan_pengingat.dart';
import '../../domain/services/pengingat_scheduler.dart';
import 'pengingat_message.dart';

/// Thin platform adapter for scheduling local reminder notifications.
class LocalPengingatScheduler implements PengingatScheduler {
  LocalPengingatScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin() {
    tzdata.initializeTimeZones();
    unawaited(_siapkan());
  }

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<String> _ketukan = StreamController<String>();

  @override
  Stream<String> get ketukanPengingat => _ketukan.stream;

  int _idFor(String kewajibanId) => kewajibanId.hashCode & 0x7fffffff;

  /// Daftarkan handler tap notifikasi, termasuk saat app dibuka dari
  /// notifikasi (cold start).
  Future<void> _siapkan() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) =>
            _terbitkanKetukan(response.payload),
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch != null && launch.didNotificationLaunchApp) {
        _terbitkanKetukan(launch.notificationResponse?.payload);
      }
    } catch (_) {
      // Platform notifikasi tidak tersedia (mis. test tanpa plugin).
    }
  }

  void _terbitkanKetukan(String? payload) {
    if (payload == null || payload.isEmpty || _ketukan.isClosed) return;
    _ketukan.add(payload);
  }

  Future<void> _siapkanTimezone() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fallback to the current tz.local (usually UTC in tests).
    }
  }

  @override
  Future<void> jadwalkanPengingat({
    required Kewajiban kewajiban,
    required PengaturanPengingat pengaturan,
  }) async {
    await _siapkanTimezone();

    final scheduled = tz.TZDateTime(
      tz.local,
      kewajiban.jatuhTempo.year,
      kewajiban.jatuhTempo.month,
      kewajiban.jatuhTempo.day,
      pengaturan.jam,
      pengaturan.menit,
    );
    // Hari jatuh tempo sudah lewat jam pengingatnya: jangan jadwalkan
    // notifikasi di masa lalu (plugin menolaknya).
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.local))) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'kassewa_pengingat',
        'Pengingat Kewajiban',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );

    await _plugin.zonedSchedule(
      id: _idFor(kewajiban.id),
      title: judulPengingat,
      body: pesanPengingat(kewajiban),
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Payload = id Kewajiban agar tap bisa membuka kartu Periode terkait.
      payload: kewajiban.id,
    );
  }

  @override
  Future<void> batalkanPengingat(String kewajibanId) async {
    await _plugin.cancel(id: _idFor(kewajibanId));
  }
}
