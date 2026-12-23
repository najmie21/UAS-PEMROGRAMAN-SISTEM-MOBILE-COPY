// ============================================================================
// KONSEP DASAR — APA ITU LOCAL NOTIFICATION?
//   - Local Notification adalah notifikasi/alarm yang dijadwalkan langsung oleh sistem HP (Android),
//     jadi tetap bisa berbunyi tepat waktu setiap hari walaupun aplikasi sedang ditutup dan tanpa internet.
//   - Timezone dipakai agar jam alarmnya pasti mengikuti WIB (Asia/Jakarta), bukan jam server luar negeri.
//
// RINGKASAN FILE: lib/services/notification_service.dart
// Peran: Mengatur inisialisasi, izin, penjadwalan, dan pembatalan notifikasi pengingat harian lokal di Android.
// Terhubung dengan:
//   - main.dart (memanggil NotificationService.init() saat aplikasi mulai)
//   - settings_controller.dart (mengaktifkan, mengubah jam, dan mematikan pengingat harian)
//   - auth_controller.dart (memanggil cancelReminder() saat user keluar akun)
//   - AndroidManifest.xml (membutuhkan 3 izin notifikasi/alarm dan 2 receiver)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "File ini mengurus alarm pengingat harian lokal di HP (WIB). Pakai ID tetap (1)
//    supaya tiap kali jam diubah, jadwal lama otomatis tertimpa dan tidak bunyi dobel.
//    Kalau jam hari ini sudah lewat, pengingat pertama otomatis digeser ke besok."
// ============================================================================

// Ambil plugin utama notifikasi lokal Android.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// Ambil data zona waktu dunia untuk package timezone.
import 'package:timezone/data/latest.dart' as tz;
// Ambil TZDateTime supaya jadwal alarm sesuai jam lokal HP.
import 'package:timezone/timezone.dart' as tz;
// Ambil Material hanya untuk memakai Color pada warna notifikasi Android.
import 'package:flutter/material.dart';

// Class NotificationService menyediakan fungsi static untuk mengatur pengingat catat harian.
class NotificationService {
  // Instance tunggal plugin notifikasi yang dipakai bersama oleh seluruh method static di class ini.
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ID notifikasi dibuat tetap (1) supaya tiap kali jadwal diubah, jadwal baru otomatis menimpa yang lama (tidak bunyi dobel).
  static const int _reminderId = 1;

  // Fungsi init: dipanggil 1 kali di main.dart sebelum runApp().
  // Tugasnya: set zona waktu ke WIB, daftarkan ikon notifikasi Android, & minta izin tampilkan notifikasi (Android 13+).
  static Future<void> init() async {
    // Muat basis data zona waktu dunia dari package timezone.
    tz.initializeTimeZones();
    // Paksa lokasi waktu lokal menjadi WIB (Asia/Jakarta) supaya jam pengingat tidak meleset.
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    // Gunakan ikon utama aplikasi (@mipmap/ic_launcher) sebagai ikon kecil di status bar Android saat notifikasi muncul.
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    // Bungkus pengaturan Android ke objek InitializationSettings lintas platform.
    const settings = InitializationSettings(android: androidInit);
    // Inisialisasi plugin notifikasi lokal.
    await _plugin.initialize(settings: settings);

    // Minta izin tampilkan notifikasi kepada user (wajib secara aturan sistem mulai Android 13 / API 33).
    // '?.' menjaga agar tidak crash jika dijalankan di platform non-Android (seperti Web).
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Fungsi requestExactAlarmPermissionIfNeeded: dipanggil saat user menyalakan toggle Pengingat di SettingsController.
  // Meminta izin "Alarms & Reminders" (exact alarm) di Android 12+ agar notifikasi bisa berbunyi tepat di menit yang diminta.
  static Future<void> requestExactAlarmPermissionIfNeeded() async {
    // Ambil implementasi khusus Android dari plugin.
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Cek apakah izin exact alarm sudah aktif; '?? false' sebagai cadangan aman jika null.
    final canExact = await androidImpl?.canScheduleExactNotifications() ?? false;
    // Jika belum diizinkan, buka dialog/halaman permintaan izin exact alarm ke pengguna.
    if (!canExact) {
      await androidImpl?.requestExactAlarmsPermission();
    }
  }

  // Fungsi hasPendingReminder: mengecek ke sistem Android apakah alarm dengan ID 1 (_reminderId) saat ini masih terjadwal.
  // Dipakai SettingsController saat membuka aplikasi untuk memastikan switch & jadwal sistem tetap sinkron.
  static Future<bool> hasPendingReminder() async {
    // Ambil semua antrean notifikasi yang terdaftar di HP.
    final pending = await _plugin.pendingNotificationRequests();
    // '.any(...)' mengembalikan true jika ditemukan minimal 1 jadwal dengan id == 1.
    return pending.any((req) => req.id == _reminderId);
  }

  // Fungsi scheduleDailyReminder: memasang alarm notifikasi berulang setiap hari pada jam & menit pilihan user.
  static Future<void> scheduleDailyReminder(int hour, int minute) async {
    // Ambil waktu sekarang menurut zona lokal WIB.
    final now = tz.TZDateTime.now(tz.local);
    // Susun target waktu jadwal pada tanggal hari ini dengan jam & menit pilihan user.
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    // Logika penting: kalau jam hari ini sudah terlewat (misal sekarang 21:00, user set 20:00),
    // geser jadwal pertama ke besok (+1 hari) agar tidak gagal atau langsung bunyi sekarang.
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    // Cek ketersediaan izin exact alarm untuk menentukan mode penjadwalan Android yang paling tepat.
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canExact = await androidImpl?.canScheduleExactNotifications() ?? false;

    // Daftarkan notifikasi terjadwal ke sistem Android.
    await _plugin.zonedSchedule(
      // Pakai ID tetap (1) agar otomatis menggantikan jadwal lama jika user ganti jam.
      id: _reminderId,
      // Judul tebal notifikasi yang muncul di bar HP.
      title: 'Waktunya Catat Keuangan Homely!',
      // Isi pesan pengingat di bawah judul notifikasi.
      body:
          'Yuk catat pemasukan & pengeluaran hari ini agar keuangan rumah tangga tetap rapi.',
      // Waktu pertama kali notifikasi akan berbunyi.
      scheduledDate: scheduled,
      // Pengaturan tampilan channel notifikasi khusus Android.
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          // ID channel unik; diberi '_V2' supaya pengaturan baru (warna/prioritas) diterapkan ulang oleh Android.
          'daily_reminder_channel_V2',
          // Nama channel yang terlihat di Pengaturan Aplikasi -> Notifikasi HP.
          'Pengingat Harian',
          // Warna aksen hijau muda solid untuk notifikasi.
          color : Color(0xFFA5D6A7),
          // Aktifkan pewarnaan latar notifikasi mengikuti 'color' di atas.
          colorized: true,
          // Importance.high membuat notifikasi muncul sebagai banner di atas layar (heads-up).
          importance: Importance.high,
          // Priority.high agar diprioritaskan sistem (khusus Android versi lebih lama).
          priority: Priority.high,
        ),
      ),
      // exactAllowWhileIdle = tetap berbunyi tepat menit meski HP dalam mode tidur (Doze);
      // jika izin exact alarm ditolak user, otomatis turun ke inexactAllowWhileIdle agar aplikasi tidak crash.
      androidScheduleMode: canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      // DateTimeComponents.time membuat jadwal otomatis diulang SETIAP HARI pada jam & menit yang sama.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Fungsi cancelReminder: dipanggil saat user mematikan toggle pengingat atau menekan Logout.
  // Menghapus jadwal alarm dengan ID 1 dari sistem Android.
  static Future<void> cancelReminder() async {
    await _plugin.cancel(id: _reminderId);
  }
}
