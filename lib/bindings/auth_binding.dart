// ============================================================================
// KONSEP DASAR — APA ITU BINDING & AUTH?
//   - Auth (Authentication) = semua urusan identitas akun (daftar, masuk, cek sesi, keluar akun).
//   - Binding = "pendaftar controller" di GetX. Binding BUKAN tempat nulis logika, melainkan
//     penghubung yang otomatis menyiapkan Controller sebelum halaman dibuka dan menghapusnya
//     dari RAM saat halaman ditutup.
//
// RINGKASAN FILE: lib/bindings/auth_binding.dart
// Peran: Mendaftarkan AuthController ke memori GetX secara permanen saat aplikasi mulai di SplashView.
// Terhubung dengan:
//   - app_pages.dart (dipasang pada GetPage AppRoutes.splash)
//   - auth_controller.dart (controller yang dibuat & disimpan oleh binding ini)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "AuthBinding otomatis membuat AuthController saat Splash dibuka dan membuatnya
//    permanen (tidak dihapus saat pindah halaman), karena status akun & tombol logout
//    tetap dibutuhkan sampai ke halaman Beranda dan Profil."
// ============================================================================

// Ambil GetX untuk class Bindings dan fungsi Get.put().
import 'package:get/get.dart';
// Ambil AuthController yang mau didaftarkan ke memori GetX.
import '../controllers/auth_controller.dart';

// Class AuthBinding dijalankan otomatis oleh GetX tepat sebelum SplashView tampil di layar.
class AuthBinding extends Bindings {
  // Method dependencies: dipanggil otomatis oleh GetX saat rute '/splash' dibuka.
  // Tidak menerima parameter; mendaftarkan AuthController dengan permanent: true biar tidak dihapus saat pindah layar.
  @override
  void dependencies() {
    // permanent: true artinya AuthController tetap hidup selama aplikasi berjalan (dibutuhkan di Splash, Register, & Profil).
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}
