import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SettingsController extends GetxController {
  static const _keyActive = 'reminder_active';
  static const _keyHour = 'reminder_hour';
  static const _keyMinute = 'reminder_minute';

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

  Future<void> _loadReminderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isReminderActive.value = prefs.getBool(_keyActive) ?? false;
    final hour = prefs.getInt(_keyHour) ?? 20;
    final minute = prefs.getInt(_keyMinute) ?? 0;
    reminderTime.value = TimeOfDay(hour: hour, minute: minute);

    // Pastikan jadwal alarm tetap terdaftar jika toggle sebelumnya aktif
    if (isReminderActive.value && !(await NotificationService.hasPendingReminder())) {
      await NotificationService.scheduleDailyReminder(hour, minute);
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
      Get.snackbar(
        'Pengingat Aktif',
        'Notifikasi harian diatur pukul ${_formatTime(reminderTime.value)}',
      );
    } else {
      await NotificationService.cancelReminder();
      Get.snackbar('Pengingat Dimatikan', 'Notifikasi harian dinonaktifkan.');
    }
  }

  Future<void> updateTime(TimeOfDay newTime) async {
    final prefs = await SharedPreferences.getInstance();
    reminderTime.value = newTime;
    await prefs.setInt(_keyHour, newTime.hour);
    await prefs.setInt(_keyMinute, newTime.minute);

    if (isReminderActive.value) {
      await NotificationService.scheduleDailyReminder(newTime.hour, newTime.minute);
      Get.snackbar(
        'Jadwal Diperbarui',
        'Pengingat diatur pukul ${_formatTime(newTime)}',
      );
    }
  }
}