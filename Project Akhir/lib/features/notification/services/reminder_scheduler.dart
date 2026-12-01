import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'notification_service.dart' show kQuizTarget;

/// Kontrak penjadwal supaya ReminderProvider bisa dites tanpa plugin.
abstract class ReminderScheduler {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> schedule(int hour, int minute);
  Future<void> cancel();
}

class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _notificationId = 1001;
  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'voca_reminder_sound',
    'Pengingat belajar',
    description: 'Pengingat harian untuk belajar kosakata',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {}
    // PENTING: plugin TIDAK di-initialize di sini. FcmNotificationService.init
    // sudah melakukannya (beserta penanganan ketukan notifikasi); memanggil
    // initialize lagi akan menimpa penanganan ketukan itu.
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? false;
    await android?.requestExactAlarmsPermission();
    return granted;
  }

  @override
  Future<void> schedule(int hour, int minute) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
      ),
    );
    final scheduledDate = nextOccurrence(hour, minute);
    try {
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: 'Waktunya belajar kosakata',
        body: 'Luangkan beberapa menit untuk latihan hari ini.',
        scheduledDate: scheduledDate,
        notificationDetails: details,
        // Ketukan notifikasi membuka layar kuis (ditangani FcmNotificationService).
        payload: kQuizTarget,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } on PlatformException {
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: 'Waktunya belajar kosakata',
        body: 'Luangkan beberapa menit untuk latihan hari ini.',
        scheduledDate: scheduledDate,
        notificationDetails: details,
        payload: kQuizTarget,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  @override
  Future<void> cancel() => _plugin.cancel(id: _notificationId);

  /// Waktu berikutnya jam:menit (hari ini bila belum lewat, selain itu besok).
  static tz.TZDateTime nextOccurrence(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!date.isAfter(now)) date = date.add(const Duration(days: 1));
    return date;
  }
}