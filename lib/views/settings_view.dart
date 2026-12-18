import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final authC = Get.find<AuthController>();
    final user = authC.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage:
                  user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
              child: user?.photoURL == null ? const Icon(Icons.person) : null,
            ),
            title: Text(user?.displayName?.isNotEmpty == true
                ? user!.displayName!
                : 'Pengguna Homely'),
            subtitle: Text(user?.email ?? '-'),
          ),
          const Divider(),
          Obx(() => SwitchListTile(
                title: const Text('Pengingat Catat Harian'),
                subtitle: Text(
                  'Setiap pukul ${controller.reminderTime.value.format(context)}',
                ),
                value: controller.isReminderActive.value,
                onChanged: controller.toggleReminder,
              )),
          ListTile(
            leading: const Icon(Icons.access_time),
            title: const Text('Ubah Jam Pengingat'),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: controller.reminderTime.value,
              );
              if (picked != null) controller.updateTime(picked);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title:
                const Text('Keluar Akun', style: TextStyle(color: Colors.red)),
            onTap: () => authC.logout(),
          ),
        ],
      ),
    );
  }
}