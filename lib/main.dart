// ============================================================================
// KONSEP DASAR — APA ITU main.dart & GetMaterialApp?
//   - main() adalah "saklar utama" yang pertama kali dinyalakan HP saat ikon aplikasi diklik.
//   - Sebelum layar muncul, kita nyalakan dulu mesin pendukungnya (Firebase, bahasa tanggal Indonesia,
//     dan notifikasi).
//   - GetMaterialApp adalah "kerangka aplikasi" versi GetX (pengganti MaterialApp biasa)
//     supaya fitur pindah halaman (Route), Binding, dan Snackbar GetX bisa dipakai di seluruh aplikasi.
//
// RINGKASAN FILE: lib/main.dart
// Peran: Titik masuk utama (entry point) aplikasi Homely.
// Terhubung dengan:
//   - firebase_options.dart (kunci & alamat koneksi Firebase per platform)
//   - notification_service.dart (inisialisasi notifikasi lokal sebelum UI tampil)
//   - app_theme.dart, app_routes.dart, app_pages.dart (tema, halaman awal Splash, dan daftar rute)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Ini file pertama yang jalan saat aplikasi dibuka. Sebelum layar tampil, aplikasi
//    menyalakan Firebase, format tanggal Indonesia (id_ID), dan izin notifikasi, lalu
//    membuka GetMaterialApp mulai dari rute '/splash'."
// ============================================================================

// Ambil firebase_core agar bisa memanggil Firebase.initializeApp() untuk menyambungkan ke server Firebase.
import 'package:firebase_core/firebase_core.dart';
// Ambil alat inti Flutter (WidgetsFlutterBinding, StatelessWidget, runApp).
import 'package:flutter/material.dart';
// Ambil GetX supaya bisa memakai GetMaterialApp (pengganti MaterialApp bawaan).
import 'package:get/get.dart';
// Ambil fungsi initializeDateFormatting untuk memuat nama bulan & hari bahasa Indonesia ('id_ID').
import 'package:intl/date_symbol_data_local.dart';
// Ambil file konfigurasi Firebase hasil `flutterfire configure`.
import 'firebase_options.dart';
// Ambil peta daftar seluruh halaman & Binding GetX.
import 'routes/app_pages.dart';
// Ambil daftar konstanta nama alamat rute halaman.
import 'routes/app_routes.dart';
// Ambil service pengatur notifikasi pengingat harian.
import 'services/notification_service.dart';
// Ambil tema warna hijau toska & font DM Sans milik Homely.
import 'utils/app_theme.dart';

// Fungsi main(): titik pertama yang dieksekusi saat aplikasi dibuka (async = karena ada proses tunggu sebelum UI tampil).
// Tidak menerima parameter dan tidak mengembalikan nilai; diakhiri dengan menjalankan HomelyApp.
void main() async {
  // Wajib dipanggil paling awal sebelum menjalankan perintah async native (Firebase/notifikasi) agar mesin Flutter siap.
  WidgetsFlutterBinding.ensureInitialized();
  // Hubungkan aplikasi ke project Firebase ('dompetku-copy') sesuai perangkat yang dipakai (Android/iOS/Web).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Muat data format tanggal Indonesia ('id_ID') supaya nama bulan keluar "Desember", bukan "December".
  await initializeDateFormatting('id_ID', null);
  // Inisialisasi zona waktu WIB (Asia/Jakarta), ikon notifikasi, dan minta izin notifikasi di HP Android.
  await NotificationService.init();
  // Mulai tampilkan aplikasi di layar HP dari widget akar HomelyApp.
  runApp(const HomelyApp());
}

// Class HomelyApp adalah widget paling luar (root) seluruh aplikasi yang membungkus tema dan navigasi GetX.
class HomelyApp extends StatelessWidget {
  const HomelyApp({super.key});

  // Method build: dipanggil Flutter untuk menggambar kerangka utama aplikasi (GetMaterialApp).
  // Menerima BuildContext, menghasilkan Widget GetMaterialApp.
  @override
  Widget build(BuildContext context) {
    // GetMaterialApp mengaktifkan seluruh fitur GetX (pindah halaman, Binding, Dialog, dan Snackbar).
    return GetMaterialApp(
      // Nama aplikasi di daftar recent apps sistem.
      title: 'Homely',
      // Hilangkan pita merah bertuliskan "DEBUG" di pojok kanan atas layar.
      debugShowCheckedModeBanner: false,
      // Pasang tema global Homely (hijau toska & huruf DM Sans) dari AppTheme.
      theme: AppTheme.lightTheme,
      // Tentukan halaman pertama yang dibuka saat app jalan = Splash ('/splash'), otomatis memicu AuthBinding.
      initialRoute: AppRoutes.splash,
      // Daftarkan seluruh pasangan rute -> halaman -> Binding dari AppPages.
      getPages: AppPages.pages,
    );
  }
}
