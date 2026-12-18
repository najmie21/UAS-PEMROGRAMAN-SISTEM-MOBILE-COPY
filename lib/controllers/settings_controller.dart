import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/notification_service.dart';

class SettingsController extends GetxController {
  var isReminderActive = false.obs;
  var reminderTime = const TimeOfDay(hour: 20, minute: 0).obs;

  Future<void> toggleReminder(bool value) async {
    isReminderActive.value = value;
    if (value) {
      await NotificationService.scheduleDailyReminder(
        reminderTime.value.hour,
        reminderTime.value.minute,
      );
      Get.snackbar('Pengingat Aktif', 'Notifikasi harian diatur pukul ${reminderTime.value.format(Get.context!)}');
    } else {
      await NotificationService.cancelReminder();
      Get.snackbar('Pengingat Dimatikan', 'Notifikasi harian dinonaktifkan.');
    }
  }

  Future<void> updateTime(TimeOfDay newTime) async {
    reminderTime.value = newTime;
    if (isReminderActive.value) {
      await NotificationService.scheduleDailyReminder(newTime.hour, newTime.minute);
      Get.snackbar('Jadwal Diperbarui', 'Pengingat diatur pukul ${newTime.format(Get.context!)}');
    }
  }
}