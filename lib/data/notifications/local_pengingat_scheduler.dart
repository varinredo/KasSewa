import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/kewajiban.dart';
import '../../domain/models/pengaturan_pengingat.dart';
import '../../domain/services/pengingat_scheduler.dart';

/// Thin platform adapter for scheduling local reminder notifications.
class LocalPengingatScheduler implements PengingatScheduler {
  LocalPengingatScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin() {
    tzdata.initializeTimeZones();
  }

  final FlutterLocalNotificationsPlugin _plugin;

  int _idFor(String kewajibanId) => kewajibanId.hashCode & 0x7fffffff;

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
      title: 'Kewajiban jatuh tempo',
      body: 'Periode ${kewajiban.nomorPeriode} belum lunas',
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> batalkanPengingat(String kewajibanId) async {
    await _plugin.cancel(id: _idFor(kewajibanId));
  }
}
