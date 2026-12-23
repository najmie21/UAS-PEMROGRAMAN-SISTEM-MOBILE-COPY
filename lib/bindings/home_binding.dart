// ============================================================================
// KONSEP DASAR — APA ITU BINDING & lazyPut?
//   - Binding = "pendaftar" yang bilang ke GetX: "Halaman Home mau dibuka, tolong siapkan
//     TransactionController, ReportController, dan SettingsController ya!"
//   - lazyPut artinya controller baru benar-benar dibuat saat tab-nya pertama kali diakses (lebih hemat RAM),
//     dan otomatis dihapus dari memori saat user keluar dari Home (logout) agar data akun lama tidak nyangkut.
//
// RINGKASAN FILE: lib/bindings/home_binding.dart
// Peran: Menyiapkan seluruh controller yang dibutuhkan oleh halaman utama HomeView (4 tab navbar).
// Terhubung dengan:
//   - app_pages.dart (dipasang pada GetPage AppRoutes.home)
//   - transaction_controller.dart, report_controller.dart, settings_controller.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "HomeBinding otomatis mendaftarkan TransactionController, ReportController,
//    dan SettingsController pakai lazyPut (hemat RAM) dan otomatis dibersihkan saat logout."
// ============================================================================

// Ambil GetX untuk class Bindings dan fungsi Get.lazyPut().
import 'package:get/get.dart';
// Ambil ReportController untuk tab Laporan.
import '../controllers/report_controller.dart';
// Ambil SettingsController untuk tab Profil & Pengaturan.
import '../controllers/settings_controller.dart';
// Ambil TransactionController untuk tab Beranda, Riwayat, dan Form Transaksi.
import '../controllers/transaction_controller.dart';

// Class HomeBinding dijalankan otomatis oleh GetX tepat sebelum HomeView tampil setelah login berhasil.
class HomeBinding extends Bindings {
  // Method dependencies: mendaftarkan 3 controller pakai lazyPut agar baru dibuat saat benar-benar dipakai.
  @override
  void dependencies() {
    // 1. Daftarkan TransactionController (mengurus catatan, saldo, grafik Beranda, & sinkronisasi offline).
    Get.lazyPut<TransactionController>(() => TransactionController());
    // 2. Daftarkan ReportController (mengurus filter bulan, 2 PieChart, & ekspor CSV).
    Get.lazyPut<ReportController>(() => ReportController());
    // 3. Daftarkan SettingsController (mengurus nyala/mati & jam pengingat harian).
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
