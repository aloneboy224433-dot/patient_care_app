import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../core/constants/app_constants.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _notifications.show(id, title, body, details);
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      AppConstants.notificationChannelId,
      AppConstants.notificationChannelName,
      channelDescription: AppConstants.notificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  static Future<void> scheduleMealReminders() async {
    final now = DateTime.now();

    await scheduleNotification(
      id: 1,
      title: 'Breakfast Time',
      body: 'Remember to record the patient breakfast details.',
      scheduledDate: DateTime(now.year, now.month, now.day, 8, 0),
    );

    await scheduleNotification(
      id: 2,
      title: 'Lunch Time',
      body: 'Remember to record the patient lunch details.',
      scheduledDate: DateTime(now.year, now.month, now.day, 13, 0),
    );

    await scheduleNotification(
      id: 3,
      title: 'Dinner Time',
      body: 'Remember to record the patient dinner details.',
      scheduledDate: DateTime(now.year, now.month, now.day, 19, 0),
    );
  }

  static Future<void> scheduleVitalsReminder() async {
    final now = DateTime.now();

    await scheduleNotification(
      id: 4,
      title: 'Vitals Check',
      body: 'Time to record patient vitals and insulin dose.',
      scheduledDate: DateTime(now.year, now.month, now.day, 9, 0),
    );

    await scheduleNotification(
      id: 5,
      title: 'Evening Vitals Check',
      body: 'Time to record evening patient vitals.',
      scheduledDate: DateTime(now.year, now.month, now.day, 21, 0),
    );
  }

  static Future<void> scheduleMedicationReminder() async {
    final now = DateTime.now();

    await scheduleNotification(
      id: 6,
      title: 'Medication Reminder',
      body: 'Check if patient has taken their medication.',
      scheduledDate: DateTime(now.year, now.month, now.day, 10, 0),
    );
  }
}
