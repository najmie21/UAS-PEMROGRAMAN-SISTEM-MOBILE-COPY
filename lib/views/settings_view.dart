import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';
import '../utils/app_theme.dart';
import 'widgets/custom_text.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final authC = Get.find<AuthController>();
    final user = authC.currentUser;
    final photo = user?.photoURL ?? '';
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Pengguna Homely';
    const fallback = Icon(Icons.person, size: 44, color: AppTheme.primary);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const CustomText('Profil & Pengaturan', fontSize: 20, fontWeight: FontWeight.w600),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            decoration: const BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.white,
                  child: photo.isEmpty
                      ? fallback
                      : ClipOval(
                          child: Image.network(photo, width: 82, height: 82, fit: BoxFit.cover, errorBuilder: (c, e, s) => fallback),
                        ),
                ),
                const SizedBox(height: 12),
                CustomText(name, fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                CustomText(user?.email ?? '-', fontSize: 12.5, color: Colors.white70, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  color: Colors.white,
                  elevation: 0,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE6ECEA)),
                  ),
                  child: Obx(
                    () => Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.primary),
                          title: const CustomText('Pengingat Catat Harian', fontWeight: FontWeight.w600),
                          subtitle: CustomText(controller.isReminderActive.value ? 'Aktif setiap hari' : 'Belum diaktifkan', fontSize: 12, color: Colors.grey),
                          value: controller.isReminderActive.value,
                          activeTrackColor: AppTheme.primary,
                          onChanged: controller.toggleReminder,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.access_time_rounded, color: Colors.orange),
                          title: const CustomText('Ubah Jam Pengingat', fontWeight: FontWeight.w600),
                          subtitle: CustomText('Setiap pukul ${controller.reminderTime.value.format(context)}', fontSize: 12, color: Colors.grey),
                          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                          onTap: () async {
                            final picked = await showTimePicker(context: context, initialTime: controller.reminderTime.value);
                            if (picked != null) controller.updateTime(picked);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout_rounded),
                    label: const CustomText('Keluar Akun', fontWeight: FontWeight.w600),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.expense,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE6ECEA)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Get.defaultDialog(
                      title: 'Keluar Akun?',
                      middleText: 'Yakin ingin keluar dari akun Homely?',
                      textConfirm: 'Keluar',
                      textCancel: 'Batal',
                      confirmTextColor: Colors.white,
                      buttonColor: AppTheme.expense,
                      onConfirm: () {
                        Get.back();
                        authC.logout();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}