import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  /// Panggil sekali di main()
  static Future<void> init() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios     = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(settings);
  }

  /// Jadwalkan notifikasi untuk 1 waktu shalat
  static Future<void> scheduleprayer({
    required int id,
    required String name,
    required String time, // format "HH:mm"
  }) async {
    final parts  = time.split(":");
    final hour   = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final now    = DateTime.now();
    var target   = DateTime(now.year, now.month, now.day, hour, minute);

    // Kalau sudah lewat hari ini → jadwalkan besok
    if (target.isBefore(now)) {
      target = target.add(const Duration(days: 1));
    }

    final tzTarget = tz.TZDateTime.from(target, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'shalat_channel',
      'Jadwal Shalat',
      channelDescription: 'Pengingat waktu shalat',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id,
      '🕌 Waktu $name',
      'Saatnya melaksanakan shalat $name',
      tzTarget,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // repeat harian
    );
  }

  /// Jadwalkan semua waktu shalat sekaligus
  static Future<void> scheduleAllPrayers(Map<String, dynamic> jadwal) async {
    await cancelAll();
    final prayers = {
      0: ("Subuh",   jadwal["subuh"]   as String),
      1: ("Dzuhur",  jadwal["dzuhur"]  as String),
      2: ("Ashar",   jadwal["ashar"]   as String),
      3: ("Maghrib", jadwal["maghrib"] as String),
      4: ("Isya",    jadwal["isya"]    as String),
    };
    for (final entry in prayers.entries) {
      await scheduleprayer(
        id:   entry.key,
        name: entry.value.$1,
        time: entry.value.$2,
      );
    }
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}