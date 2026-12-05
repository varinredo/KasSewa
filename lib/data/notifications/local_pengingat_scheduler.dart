import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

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

  @override
  Future<void> jadwalkanPengingat({
    required Kewajiban kewajiban,
    required PengaturanPengingat pengaturan,
  }) async {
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
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  @override
  Future<void> batalkanPengingat(String kewajibanId) async {
    await _plugin.cancel(id: _idFor(kewajibanId));
  }
}
