import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static bool _notificationsEnabled = true;
  static int _reminderDay = 3;

  static bool get notificationsEnabled => _notificationsEnabled;
  static int get reminderDay => _reminderDay;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    _reminderDay = prefs.getInt('reminder_day') ?? 3;
    if (kDebugMode) {
      print("Notification service initialized. Enabled: $_notificationsEnabled, Day: $_reminderDay");
    }
  }

  static Future<void> setReminderEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    if (kDebugMode) {
      print("Notifications set to: $enabled");
    }
  }

  static Future<void> setReminderDay(int day) async {
    _reminderDay = day;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_day', day);
    if (kDebugMode) {
      print("Notifications reminder day set to: $day");
    }
  }

  static Future<void> showInstantNotification(String title, String body) async {
    // Standard mock notification print or debug log, and can trigger native notifications if initialized
    if (!_notificationsEnabled) return;
    if (kDebugMode) {
      print("TRIGGERED LOCAL NOTIFICATION: [$title] - $body");
    }
  }
}
