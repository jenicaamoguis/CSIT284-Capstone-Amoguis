
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/class_schedule.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'class_reminders';
  static const String _channelName = 'Class Reminders';

  static Future<void> initialize() async {
    if (kIsWeb) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Manila'));

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _notifications.initialize(
      settings: initializationSettings,
    );
  }

  static Future<bool> requestPermission() async {
    if (kIsWeb) return false;

    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final granted = await android?.requestNotificationsPermission();

    return granted ?? false;
  }

  static Future<void> scheduleWeeklyReminders(
    List<ClassSchedule> schedules,
  ) async {
    if (kIsWeb) return;

    await _notifications.cancelAll();

    final now = tz.TZDateTime.now(tz.local);

    for (final schedule in schedules) {
      final reminderMinutes =
          schedule.startMinutes - 10;

      final reminderHour = reminderMinutes ~/ 60;
      final reminderMinute = reminderMinutes % 60;

      var daysUntilClass =
          (schedule.dayOfWeek - now.weekday + 7) % 7;

      var reminderDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + daysUntilClass,
        reminderHour,
        reminderMinute,
      );

      if (!reminderDate.isAfter(now)) {
        daysUntilClass += 7;

        reminderDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + daysUntilClass,
          reminderHour,
          reminderMinute,
        );
      }

      await _notifications.zonedSchedule(
        id: _notificationId(schedule),
        title: 'Upcoming Class',
        body:
            '${schedule.subjectCode} - ${schedule.descriptiveTitle} starts in 10 minutes.',
        scheduledDate: reminderDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription:
                'Reminders 10 minutes before scheduled classes.',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode:
            AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents:
            DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  static Future<void> cancelAllReminders() async {
    if (kIsWeb) return;

    await _notifications.cancelAll();
  }

  static int _notificationId(ClassSchedule schedule) {
    final value = '${schedule.subjectCode}_${schedule.dayOfWeek}_'
        '${schedule.startHour}_${schedule.startMinute}';

    return value.codeUnits.fold<int>(
      0,
      (previous, character) =>
          (previous * 31 + character) & 0x7fffffff,
    );
  }
}
