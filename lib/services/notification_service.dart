import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  // ✅ Initialize notification system
  Future<void> initializeNotifications() async {
    tzdata.initializeTimeZones();

    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
    InitializationSettings(android: androidInit);

    await _plugin.initialize(initSettings);
  }

  // ✅ Schedule notification at specific time
  Future<void> scheduleNotification(
      dynamic task, // TaskModel or any object with .title, .description
      DateTime scheduledTime,
      String title,
      String body,
      ) async {
    if (scheduledTime.isBefore(DateTime.now())) return; // Skip past times

    final int id = task.hashCode; // Unique ID based on task

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'todo_channel',
          'To-Do Notifications',
          channelDescription: 'Reminders for upcoming and overdue tasks',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // ✅ Cancel all notifications (useful when deleting all tasks)
  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  // ✅ Cancel a specific task's notification
  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  // ✅ For debugging: check if notifications are working
  Future<void> showInstantNotification(
      String title, String body) async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'todo_channel',
        'To-Do Notifications',
        channelDescription: 'Reminders for upcoming and overdue tasks',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }
}
