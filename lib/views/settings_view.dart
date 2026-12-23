// ============================================================================
// KONSEP DASAR — HALAMAN PROFIL & PENGATURAN
//   - Halaman ini menggabungkan 2 controller sekaligus: AuthController (untuk menampilkan nama,
//     email, foto akun Google, & tombol Keluar Akun) serta SettingsController (untuk mengatur
//     nyala/mati & jam pengingat harian).
//
// RINGKASAN FILE: lib/views/settings_view.dart
// Peran: Halaman Tab Profil & Pengaturan (tab ke-4 di HomeView).
// Terhubung dengan:
//   - home_view.dart & app_pages.dart (Tab Profil / rute AppRoutes.settings)
//   - auth_controller.dart & settings_controller.dart
//   - app_theme.dart & custom_text.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Halaman Profil menampilkan foto akun Google (atau ikon orang cadangan kalau offline),
//    nama, email, tombol nyala/mati & jam pengingat harian, serta tombol Keluar Akun
//    dengan kotak tanya konfirmasi sebelum logout."
// ============================================================================

// Ambil alat tampilan Flutter (Scaffold, ListView, CircleAvatar, Image.network, SwitchListTile, showTimePicker, OutlinedButton).
import 'package:flutter/material.dart';
// Ambil GetX untuk GetView<SettingsController>, Get.find<AuthController>(), Obx, & Get.defaultDialog().
import 'package:get/get.dart';
// Ambil AuthController untuk info akun & tombol Keluar Akun.
import '../controllers/auth_controller.dart';
// Ambil SettingsController untuk tombol switch & jam pengingat harian.
import '../controllers/settings_controller.dart';
// Ambil warna tema utama.
import '../utils/app_theme.dart';
// Ambil widget teks DM Sans.
import 'widgets/custom_text.dart';

// Class SettingsView memakai GetView<SettingsController> agar langsung punya properti 'controller' ke SettingsController.
class SettingsView extends GetView<SettingsController> {
  // Constructor konstan; super.key adalah identitas widget bagi Flutter.
  const SettingsView({super.key});

  // Method build: menggambar header hijau melengkung profil akun, kartu pengingat harian, & tombol Keluar Akun.
  @override
  Widget build(BuildContext context) {
    // Ambil AuthController yang bersifat permanen (dibuat di AuthBinding) untuk info akun & aksi logout.
    final authC = Get.find<AuthController>();
    // Ambil objek User Firebase yang sedang login saat ini (bisa null kalau entah bagaimana belum login).
    final user = authC.currentUser;
    // Ambil link foto profil Google; '?.' cegah crash jika user null, '?? ""' ganti dengan string kosong jika tidak punya foto.
    final photo = user?.photoURL ?? '';
    // Cek apakah akun punya nama (displayName) yang tidak kosong setelah di-trim.
    // Jika ada -> tampilkan nama aslinya; jika kosong -> tampilkan teks cadangan 'Pengguna Homely'.
    final name = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : 'Pengguna Homely';
    // Widget ikon orang cadangan yang dipakai jika foto Google kosong atau gagal dimuat saat offline.
    const fallback = Icon(Icons.person, size: 44, color: AppTheme.primary);

    // Scaffold membentuk kerangka halaman dengan AppBar di atas & isi di body.
    return Scaffold(
      // Header atas halaman Profil & Pengaturan.
      appBar: AppBar(
        // elevation: 0 menghilangkan garis bayangan di bawah AppBar supaya menyatu mulus dengan banner hijau di bawahnya.
        elevation: 0,
        title: const CustomText('Profil & Pengaturan', fontSize: 20, fontWeight: FontWeight.w600),
      ),
      // ListView supaya seluruh halaman tetap bisa digulir pada layar HP kecil.
      body: ListView(
        // padding: EdgeInsets.zero membiarkan banner hijau atas menempel penuh ke tepi kiri, kanan, dan atas.
        padding: EdgeInsets.zero,
        children: [
          // BAGIAN ATAS: Header hijau melengkung berisi foto profil, nama, & alamat email akun.
          Container(
            // Ruang dalam: kiri/kanan 24, atas 12, bawah 24 piksel.
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            decoration: const BoxDecoration(
              // Warna latar hijau utama Homely.
              color: AppTheme.primary,
              // Melengkungkan kedua sudut bawah container (radius 28) agar tampak modern.
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              children: [
                // Wadah foto profil berbentuk lingkaran dengan latar putih.
                CircleAvatar(
                  // Jari-jari lingkaran 44 piksel (diameter 88 piksel).
                  radius: 44,
                  backgroundColor: Colors.white,
                  // Kalau link foto kosong langsung tampilkan ikon 'fallback'; kalau ada muat gambarnya dari internet.
                  child: photo.isEmpty
                      ? fallback
                      // ClipOval memotong foto persegi dari Google menjadi bentuk lingkaran pas di dalam CircleAvatar.
                      : ClipOval(
                          // Image.network mengunduh foto; errorBuilder menangkap kegagalan (misal offline) lalu menampilkan ikon fallback (anti-error).
                          child: Image.network(photo, width: 82, height: 82, fit: BoxFit.cover, errorBuilder: (c, e, s) => fallback),
                        ),
                ),
                // Jarak vertikal 12 piksel antara foto dan nama.
                const SizedBox(height: 12),
                // Nama akun warna putih tebal; dipotong "..." jika sangat panjang.
                CustomText(name, fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, maxLines: 1, overflow: TextOverflow.ellipsis),
                // Jarak tipis 2 piksel antara nama dan email.
                const SizedBox(height: 2),
                // Alamat email akun warna putih agak transparan (white70); tampil '-' jika null.
                CustomText(user?.email ?? '-', fontSize: 12.5, color: Colors.white70, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          // BAGIAN BAWAH: Kartu pengaturan pengingat harian + tombol Keluar Akun.
          Padding(
            // Beri jarak pinggir 16 piksel agar kartu tidak menempel tepi layar.
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Kartu putih berisi 2 baris pengaturan (Switch pengingat & Ubah Jam).
                Card(
                  // Hilangkan margin bawaan Card karena sudah diatur oleh Padding di atas.
                  margin: EdgeInsets.zero,
                  color: Colors.white,
                  // Hilangkan bayangan tebal, diganti garis tepi tipis agar tampilan datar & bersih.
                  elevation: 0,
                  // Memotong isi kartu mengikuti sudut membulat 16 piksel (termasuk efek ripple saat baris diketuk).
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE6ECEA)),
                  ),
                  // Obx memantau isReminderActive & reminderTime di SettingsController; tiap diubah UI langsung ikut berganti.
                  child: Obx(
                    () => Column(
                      children: [
                        // Baris pertama: tombol geser (switch) untuk menyalakan / mematikan notifikasi pengingat harian.
                        SwitchListTile(
                          // Ikon lonceng aktif di sisi kiri.
                          secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.primary),
                          // Judul baris pengaturan.
                          title: const CustomText('Pengingat Catat Harian', fontWeight: FontWeight.w600),
                          // Subjudul dinamis mengikuti status switch saat ini.
                          subtitle: CustomText(controller.isReminderActive.value ? 'Aktif setiap hari' : 'Belum diaktifkan', fontSize: 12, color: Colors.grey),
                          // Nilai nyala/mati switch diambil langsung dari variabel reaktif controller.
                          value: controller.isReminderActive.value,
                          // Warna jalur switch saat posisi menyala (hijau utama Homely).
                          activeTrackColor: AppTheme.primary,
                          // Saat switch digeser user, otomatis jalankan toggleReminder(bool) di SettingsController.
                          onChanged: controller.toggleReminder,
                        ),
                        // Garis pemisah tipis setinggi 1 piksel di antara baris switch dan baris jam.
                        const Divider(height: 1),
                        // Baris kedua: membuka pemilih jam untuk menentukan pukul berapa alarm pengingat berbunyi tiap hari.
                        ListTile(
                          // Ikon jam warna oranye di sisi kiri.
                          leading: const Icon(Icons.access_time_rounded, color: Colors.orange),
                          // Judul baris.
                          title: const CustomText('Ubah Jam Pengingat', fontWeight: FontWeight.w600),
                          // Tampilkan jam terpilih diformat otomatis sesuai pengaturan jam HP (.format(context), contoh: "20.00").
                          subtitle: CustomText('Setiap pukul ${controller.reminderTime.value.format(context)}', fontSize: 12, color: Colors.grey),
                          // Ikon panah kecil ke kanan menandakan baris ini bisa diketuk.
                          trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                          // 'async' karena harus menunggu (await) user selesai memilih jam di popup jam.
                          onTap: () async {
                            // Buka popup jam bawaan Flutter dengan posisi jarum awal sesuai reminderTime saat ini.
                            final picked = await showTimePicker(context: context, initialTime: controller.reminderTime.value);
                            // Hanya simpan dan jadwalkan ulang jika user menekan OK (picked != null).
                            if (picked != null) controller.updateTime(picked);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // Jarak vertikal 16 piksel sebelum tombol Keluar Akun.
                const SizedBox(height: 16),
                // SizedBox selebar layar (double.infinity) agar tombol Keluar Akun rata kiri-kanan dengan kartu di atasnya.
                SizedBox(
                  width: double.infinity,
                  // Tombol bergaris tepi dengan ikon keluar di sisi kiri teks.
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.logout_rounded),
                    label: const CustomText('Keluar Akun', fontWeight: FontWeight.w600),
                    style: OutlinedButton.styleFrom(
                      // Warna teks & ikon merah (AppTheme.expense) menandakan aksi sensitif / keluar akun.
                      foregroundColor: AppTheme.expense,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE6ECEA)),
                      // Padding atas-bawah 14 piksel agar tombol nyaman ditekan.
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      // Sudut membulat 14 piksel.
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    // Saat ditekan, jangan langsung logout — tampilkan dialog konfirmasi dulu biar tidak kepencet.
                    onPressed: () => Get.defaultDialog(
                      title: 'Keluar Akun?',
                      middleText: 'Yakin ingin keluar dari akun Homely?',
                      textConfirm: 'Keluar',
                      textCancel: 'Batal',
                      confirmTextColor: Colors.white,
                      buttonColor: AppTheme.expense,
                      onConfirm: () {
                        // Tutup popup dialog konfirmasi terlebih dahulu.
                        Get.back();
                        // Jalankan logout di AuthController (batalkan pengingat -> keluar Google & Firebase -> balik ke Login).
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
