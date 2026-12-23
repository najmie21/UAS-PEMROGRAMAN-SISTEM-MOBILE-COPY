// ============================================================================
// KONSEP DASAR — APA ITU SHARED PREFERENCES?
//   - SharedPreferences adalah tempat menyimpan pengaturan kecil di HP dalam bentuk pasangan kunci-nilai
//     (seperti catatan tempel: "pengingat aktif? ya", "jam berapa? 20:00") yang tidak hilang saat HP ditutup.
//   - Di sini nama kuncinya ditambah UID akun di belakangnya supaya jam pengingat antar akun tidak tertukar.
//
// RINGKASAN FILE: lib/controllers/settings_controller.dart
// Peran: Mengelola preferensi pengingat harian per akun (status aktif & jam) via SharedPreferences & NotificationService.
// Terhubung dengan:
//   - home_binding.dart & settings_binding.dart (mendaftarkan SettingsController)
//   - notification_service.dart (menjadwalkan & membatalkan alarm harian Android)
//   - settings_view.dart (menampilkan tombol switch & pemilih jam TimePicker)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "File ini menyimpan pilihan nyala/mati dan jam pengingat harian ke SharedPreferences
//    dengan kunci unik per akun (_uid) biar nggak tertukar saat ganti akun, lalu
//    meneruskannya ke NotificationService dan menampilkan snackbar hijau muda."
// ============================================================================

// Ambil firebase_auth untuk mengambil kode akun (UID) user yang lagi login.
import 'package:firebase_auth/firebase_auth.dart';
// Ambil Material untuk TimeOfDay, warna, ikon, dan margin snackbar.
import 'package:flutter/material.dart';
// Ambil GetX untuk GetxController, .obs, dan Get.snackbar.
import 'package:get/get.dart';
// Ambil shared_preferences untuk menyimpan pengaturan pengingat secara permanen di HP.
import 'package:shared_preferences/shared_preferences.dart';
// Ambil NotificationService untuk memasang/membatalkan alarm notifikasi di HP.
import '../services/notification_service.dart';

// Class SettingsController menyimpan status nyala/mati dan jam pengingat harian milik akun yang sedang aktif.
class SettingsController extends GetxController {
  // Ambil kode unik akun (UID) user yang sedang login; pakai 'guest' sebagai cadangan jika null agar key tetap aman.
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  // Nama kunci penyimpanan SharedPreferences dibuat unik dengan menambahkan _uid di belakangnya
  // agar preferensi pengingat akun A tidak tertimpa/tertukar dengan akun B di HP yang sama.
  String get _keyActive => 'reminder_active_$_uid';
  // Kunci penyimpanan nilai jam (0–23).
  String get _keyHour => 'reminder_hour_$_uid';
  // Kunci penyimpanan nilai menit (0–59).
  String get _keyMinute => 'reminder_minute_$_uid';

  // Warna hijau muda solid (hex 0xFFA5D6A7) untuk snackbar pengaturan pengingat.
  static const Color _notifGreen = Color(0xFFA5D6A7);

  // Status tombol switch pengingat (awalnya mati / false; .obs membuat Switch di SettingsView ikut update otomatis).
  var isReminderActive = false.obs;
  // Jam pengingat terpilih (awalnya pukul 20:00 malam; .obs membuat teks jam di SettingsView ikut update otomatis).
  var reminderTime = const TimeOfDay(hour: 20, minute: 0).obs;

  // Lifecycle onInit: otomatis jalan sekali saat SettingsController dibuat -> langsung baca pengaturan lama dari HP.
  @override
  void onInit() {
    // Wajib panggil onInit() class induk dulu.
    super.onInit();
    // Muat status switch & jam tersimpan dari SharedPreferences.
    _loadReminderSettings();
  }

  // Fungsi _formatTime: merapikan angka jam & menit jadi selalu 2 digit (contoh: 8 & 5 -> "08:05").
  String _formatTime(TimeOfDay time) {
    // padLeft(2, '0') menambahkan angka '0' di depan jika panjang string baru 1 digit.
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    // Gabungkan jam dan menit dipisah tanda titik dua ':'.
    return '$h:$m';
  }

  // Fungsi _showNotif: memunculkan kotak pesan (snackbar) hijau muda solid di bagian atas layar.
  // Parameter 'icon' bersifat opsional dengan ikon bawaan lonceng aktif.
  void _showNotif(String title, String message, {IconData icon = Icons.notifications_active_outlined}) {
    Get.snackbar(
      title,
      message,
      // Warna latar hijau muda solid.
      backgroundColor: _notifGreen,
      // Teks hitam agar kontras & mudah dibaca di atas hijau muda.
      colorText: Colors.black,
      // barBlur: 0 & overlayBlur: 0 mematikan efek transparan/blur.
      barBlur: 0,
      overlayBlur: 0,
      // Muncul di atas layar.
      snackPosition: SnackPosition.TOP,
      // Jarak pinggir 16 piksel dari tepi layar.
      margin: const EdgeInsets.all(16),
      // Sudut kotak membulat 12 piksel.
      borderRadius: 12,
      // Hilang otomatis setelah 3 detik.
      duration: const Duration(seconds: 3),
      // Ikon hitam lembut di sebelah kiri teks.
      icon: Icon(icon, color: Colors.black87),
    );
  }

  // Fungsi _loadReminderSettings: dipanggil dari onInit() untuk membaca pengaturan dari SharedPreferences
  // lalu menyamakan jadwal alarm di sistem Android dengan preferensi akun yang sedang login.
  Future<void> _loadReminderSettings() async {
    // Buka akses ke penyimpanan SharedPreferences di HP.
    final prefs = await SharedPreferences.getInstance();
    // Ambil status nyala/mati terakhir; '?? false' berarti default mati jika belum pernah diatur.
    isReminderActive.value = prefs.getBool(_keyActive) ?? false;
    // Ambil jam terakhir (default 20 = jam 8 malam).
    final hour = prefs.getInt(_keyHour) ?? 20;
    // Ambil menit terakhir (default 00).
    final minute = prefs.getInt(_keyMinute) ?? 0;
    // Pasang jam & menit tersebut ke variabel reaktif reminderTime.
    reminderTime.value = TimeOfDay(hour: hour, minute: minute);

    // Pastikan jadwal alarm sistem Android selalu cocok dengan akun yang sedang login:
    if (isReminderActive.value) {
      // Kalau di akun ini seharusnya aktif tapi belum ada di jadwal Android (misal habis ganti akun), pasang ulang jadwalnya.
      if (!(await NotificationService.hasPendingReminder())) {
        await NotificationService.scheduleDailyReminder(hour, minute);
      }
    } else {
      // Kalau di akun ini nonaktif, batalkan alarm agar tidak ada sisa pengingat dari akun sebelumnya.
      await NotificationService.cancelReminder();
    }
  }

  // Fungsi toggleReminder: dipanggil saat user menggeser Switch "Pengingat Catat Harian" di SettingsView.
  // Menerima bool value (true = nyalakan, false = matikan), simpan ke HP, atur alarm, lalu munculkan snackbar.
  Future<void> toggleReminder(bool value) async {
    // Buka SharedPreferences.
    final prefs = await SharedPreferences.getInstance();
    // Langsung ubah nilai reaktif supaya tampilan switch ikut bergerak seketika.
    isReminderActive.value = value;
    // Simpan pilihan baru secara permanen ke memori HP.
    await prefs.setBool(_keyActive, value);

    // Jika user menyalakan pengingat:
    if (value) {
      // Minta izin alarm tepat waktu dulu jika HP Android 12+ belum mengizinkan.
      await NotificationService.requestExactAlarmPermissionIfNeeded();
      // Jadwalkan notifikasi harian berulang pada jam & menit yang sedang tersimpan.
      await NotificationService.scheduleDailyReminder(
        reminderTime.value.hour,
        reminderTime.value.minute,
      );
      // Beri tahu user lewat snackbar hijau muda jam berapa pengingat aktif.
      _showNotif(
        'Pengingat Aktif',
        'Notifikasi harian diatur pukul ${_formatTime(reminderTime.value)}',
      );
    } else {
      // Jika user mematikan pengingat: batalkan jadwal alarm harian di sistem Android.
      await NotificationService.cancelReminder();
      // Tampilkan snackbar konfirmasi dengan ikon lonceng dicoret.
      _showNotif(
        'Pengingat Dimatikan',
        'Notifikasi harian dinonaktifkan.',
        icon: Icons.notifications_off_outlined,
      );
    }
  }

  // Fungsi updateTime: dipanggil dari SettingsView setelah user menekan OK di dialog jam (TimePicker).
  // Menerima TimeOfDay newTime; simpan ke HP & langsung perbarui jadwal alarm jika pengingat sedang aktif.
  Future<void> updateTime(TimeOfDay newTime) async {
    // Buka SharedPreferences.
    final prefs = await SharedPreferences.getInstance();
    // Perbarui variabel reaktif agar tulisan "Setiap pukul ..." di layar langsung berubah.
    reminderTime.value = newTime;
    // Simpan jam baru secara permanen.
    await prefs.setInt(_keyHour, newTime.hour);
    // Simpan menit baru secara permanen.
    await prefs.setInt(_keyMinute, newTime.minute);

    // Hanya jadwalkan ulang alarm Android jika switch pengingat saat ini memang sedang menyala.
    if (isReminderActive.value) {
      await NotificationService.scheduleDailyReminder(newTime.hour, newTime.minute);
      // Tampilkan snackbar hijau muda konfirmasi perubahan jam.
      _showNotif(
        'Jadwal Diperbarui',
        'Pengingat diatur pukul ${_formatTime(newTime)}',
        icon: Icons.access_time,
      );
    }
  }
}
