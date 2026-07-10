import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SettingsProvider with ChangeNotifier {
  bool _notificationsEnabled = true;
  int _reminderDay = 3;
  String _language = 'English';

  bool get notificationsEnabled => _notificationsEnabled;
  int get reminderDay => _reminderDay;
  String get language => _language;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    _reminderDay = prefs.getInt('reminder_day') ?? 3;
    _language = prefs.getString('language') ?? 'English';
    notifyListeners();
  }

  Future<void> toggleNotifications(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    await NotificationService.setReminderEnabled(value);
    notifyListeners();
  }

  Future<void> setReminderDay(int day) async {
    _reminderDay = day;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminder_day', day);
    await NotificationService.setReminderDay(day);
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    notifyListeners();
  }
}
