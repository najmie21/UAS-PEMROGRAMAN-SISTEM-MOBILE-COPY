// ============================================================================
// KONSEP DASAR — APA BEDANYA app_routes.dart DAN app_pages.dart?
//   - app_routes.dart cuma daftar NAMA alamatnya ('/login', '/home', dll).
//   - app_pages.dart adalah "petanya" yang memasangkan: kalau user pergi ke alamat '/home',
//     tampilkan halaman HomeView DAN jalankan HomeBinding terlebih dulu untuk menyiapkan controller-nya.
//
// RINGKASAN FILE: lib/routes/app_pages.dart
// Peran: Mendaftarkan pemetaan setiap nama rute (AppRoutes) ke halaman (View) dan Binding GetX-nya.
// Terhubung dengan:
//   - main.dart (dipasang ke getPages: AppPages.pages di GetMaterialApp)
//   - app_routes.dart, semua file di bindings/, dan semua halaman di views/
// ============================================================================

// Ambil GetX untuk memakai class GetPage.
import 'package:get/get.dart';
// Ambil AuthBinding untuk menyiapkan AuthController saat aplikasi mulai di Splash.
import '../bindings/auth_binding.dart';
// Ambil halaman Login.
import '../views/login_view.dart';
// Ambil halaman Splash.
import '../views/splash_view.dart';
// Ambil daftar konstanta nama alamat rute.
import 'app_routes.dart';
// Ambil HomeBinding untuk menyiapkan Transaction, Report, dan SettingsController di Home.
import '../bindings/home_binding.dart';
// Ambil ReportBinding khusus halaman Laporan.
import '../bindings/report_binding.dart';
// Ambil SettingsBinding khusus halaman Profil/Pengaturan.
import '../bindings/settings_binding.dart';
// Ambil halaman utama HomeView.
import '../views/home_view.dart';
// Ambil halaman Laporan.
import '../views/report_view.dart';
// Ambil halaman Profil/Pengaturan.
import '../views/settings_view.dart';
// Ambil halaman Form Transaksi.
import '../views/transaction_form_view.dart';

// Class AppPages menampung seluruh daftar halaman yang dikenali oleh navigasi GetX.
// Dipanggil sekali di main.dart saat membangun GetMaterialApp.
class AppPages {
 // Daftar GetPage: setiap baris memasangkan 1 alamat rute -> widget halamannya -> Binding-nya (opsional).
 static final pages = [
  // Alamat '/splash': buka SplashView + jalankan AuthBinding agar AuthController aktif permanen.
  GetPage(name: AppRoutes.splash, page: () => const SplashView(), binding: AuthBinding()),
  // Alamat '/login': buka LoginView (AuthController sudah siap dari AuthBinding).
  GetPage(name: AppRoutes.login, page: () => const LoginView()),
  // Alamat '/home': buka HomeView + jalankan HomeBinding (siapkan controller untuk semua 4 tab navbar).
  GetPage(name: AppRoutes.home, page: () => const HomeView(), binding: HomeBinding()),
  // Alamat '/transaction-form': buka form tambah/edit/hapus transaksi (pakai TransactionController yang sudah ada).
  GetPage(name: AppRoutes.transactionForm, page: () => const TransactionFormView()),
  // Alamat '/report': buka ReportView + jalankan ReportBinding jika dibuka langsung lewat rute.
  GetPage(name: AppRoutes.report, page: () => const ReportView(), binding: ReportBinding()),
  // Alamat '/settings': buka SettingsView + jalankan SettingsBinding jika dibuka langsung lewat rute.
  GetPage(name: AppRoutes.settings, page: () => const SettingsView(), binding: SettingsBinding()),
];
}
