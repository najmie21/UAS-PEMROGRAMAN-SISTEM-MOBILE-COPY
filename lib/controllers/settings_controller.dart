import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SettingsController extends GetxController {
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  String get _keyActive => 'reminder_active_$_uid';
  String get _keyHour => 'reminder_hour_$_uid';
  String get _keyMinute => 'reminder_minute_$_uid';

  static const Color _notifGreen = Color(0xFFA5D6A7);

  var isReminderActive = false.obs;
  var reminderTime = const TimeOfDay(hour: 20, minute: 0).obs;

  @override
  void onInit() {
    super.onInit();
    _loadReminderSettings();
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _showNotif(String title, String message, {IconData icon = Icons.notifications_active_outlined}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: _notifGreen,
      colorText: Colors.black,
      barBlur: 0,
      overlayBlur: 0,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: Icon(icon, color: Colors.black87),
    );
  }

  Future<void> _loadReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isReminderActive.value = prefs.getBool(_keyActive) ?? false;
    final hour = prefs.getInt(_keyHour) ?? 20;
    final minute = prefs.getInt(_keyMinute) ?? 0;
    reminderTime.value = TimeOfDay(hour: hour, minute: minute);

    if (isReminderActive.value) {
      if (!(await NotificationService.hasPendingReminder())) {
        await NotificationService.scheduleDailyReminder(hour, minute);
      }
    } else {
      await NotificationService.cancelReminder();
    }
  }

  Future<void> toggleReminder(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    isReminderActive.value = value;
    await prefs.setBool(_keyActive, value);

    if (value) {
      await NotificationService.requestExactAlarmPermissionIfNeeded();
      await NotificationService.scheduleDailyReminder(
        reminderTime.value.hour,
        reminderTime.value.minute,
      );
      _showNotif(
        'Pengingat Aktif',
        'Notifikasi harian diatur pukul ${_formatTime(reminderTime.value)}',
      );
    } else {
      await NotificationService.cancelReminder();
      _showNotif(
        'Pengingat Dimatikan',
        'Notifikasi harian dinonaktifkan.',
        icon: Icons.notifications_off_outlined,
      );
    }
  }

  Future<void> updateTime(TimeOfDay newTime) async {
    final prefs = await SharedPreferences.getInstance();
    reminderTime.value = newTime;
    await prefs.setInt(_keyHour, newTime.hour);
    await prefs.setInt(_keyMinute, newTime.minute);

    if (isReminderActive.value) {
      await NotificationService.scheduleDailyReminder(newTime.hour, newTime.minute);
      _showNotif(
        'Jadwal Diperbarui',
        'Pengingat diatur pukul ${_formatTime(newTime)}',
        icon: Icons.access_time,
      );
    }
  }
}