// ============================================================================
// KONSEP DASAR — APA ITU ROUTE (RUTE)?
//   - Route adalah "alamat halaman" di aplikasi (mirip alamat URL website: /login, /home).
//   - Semua nama alamat dikumpulkan di file ini supaya kalau mau pindah halaman cukup tulis
//     AppRoutes.home (tidak perlu ketik manual '/home' yang rawan salah ketik / typo).
//
// RINGKASAN FILE: lib/routes/app_routes.dart
// Peran: Menyimpan daftar konstanta nama rute halaman GetX.
// Terhubung dengan:
//   - app_pages.dart (memetakan tiap alamat rute ke halaman View & Binding-nya)
//   - main.dart (initialRoute: AppRoutes.splash)
//   - auth_controller.dart, login_view.dart, home_view.dart, transaction_history_view.dart (navigasi)
// ============================================================================

// Class abstract AppRoutes berisi kumpulan konstanta alamat halaman (tidak perlu dibuat objeknya).
// Dipakai setiap kali aplikasi memanggil Get.toNamed(...) atau Get.offAllNamed(...).
abstract class AppRoutes {
  // Alamat layar pembuka (SplashView) untuk mengecek sesi login otomatis.
  static const splash = '/splash';
  // Alamat halaman masuk akun (LoginView — Email & Google).
  static const login = '/login';
  // Alamat halaman daftar akun baru (RegisterView).
  static const register = '/register';
  // Alamat halaman utama setelah login (HomeView dengan menu 4 tab di bawah).
  static const home = '/home';
  // Alamat halaman form tambah, edit, & hapus transaksi (TransactionFormView).
  static const transactionForm = '/transaction-form';
  // Alamat halaman laporan bulanan (ReportView) jika dibuka langsung.
  static const report = '/report';
  // Alamat halaman profil & pengaturan (SettingsView) jika dibuka langsung.
  static const settings = '/settings';
}
