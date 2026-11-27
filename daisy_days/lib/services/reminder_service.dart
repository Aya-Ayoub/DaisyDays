
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'web_notification_stub.dart'
    if (dart.library.html) 'web_notification_web.dart';

class ReminderService {
  ReminderService._();

  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const int _reminderId = 1001;

  static Timer? _webTimer;
  static int? _webHour;
  static int? _webMinute;
  static String? _lastNotificationDate;

  static bool get isSupported {
    if (kIsWeb) return true;
    return Platform.isAndroid;
  }

  static Future<void> initialize() async {
    if (kIsWeb) return;
    if (!Platform.isAndroid) return;

    tz.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings: settings);
  }

  static Future<bool> requestPermission() async {
    if (kIsWeb) {
      return WebNotificationService.requestPermission();
    }

    if (!Platform.isAndroid) return false;

    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) return false;

    return await android.requestNotificationsPermission() ?? false;
  }

  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    if (kIsWeb) {
      _webHour = hour;
      _webMinute = minute;

      _webTimer?.cancel();

      _webTimer = Timer.periodic(
        const Duration(seconds: 20),
        (_) {
          final now = DateTime.now();

          final today =
              '${now.year}-${now.month}-${now.day}';

          if (now.hour == _webHour &&
              now.minute == _webMinute &&
              _lastNotificationDate != today) {
            _lastNotificationDate = today;

            WebNotificationService.show(
              'A little moment for you 🌷',
              'Take a breath, slow down, and do something kind for yourself.',
            );
          }
        },
      );

      return;
    }

    if (!Platform.isAndroid) return;

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_self_care_channel',
        'Daily Self-Care Reminder',
        channelDescription:
            'A gentle reminder to take care of yourself.',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _notifications.zonedSchedule(
      id: _reminderId,
      title: 'A little moment for you 🌷',
      body: 'Take a breath, slow down, and do something kind for yourself.',
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelReminder() async {
    if (kIsWeb) {
      _webTimer?.cancel();
      _webTimer = null;
      _webHour = null;
      _webMinute = null;
      _lastNotificationDate = null;
      return;
    }

    if (!Platform.isAndroid) return;

    await _notifications.cancel(id: _reminderId);
  }
}
