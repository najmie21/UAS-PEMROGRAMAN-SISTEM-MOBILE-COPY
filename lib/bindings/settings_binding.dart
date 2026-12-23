// ============================================================================
// KONSEP DASAR — APA ITU SETTINGS BINDING?
//   - Binding adalah "pendaftar controller" di GetX.
//   - SettingsBinding khusus menyiapkan SettingsController secara otomatis jika halaman
//     Pengaturan/Profil ('/settings') dibuka langsung melalui rute, bukan dari tab navbar HomeView.
//
// RINGKASAN FILE: lib/bindings/settings_binding.dart
// Peran: Menyiapkan SettingsController untuk rute '/settings'.
// Terhubung dengan:
//   - app_pages.dart (dipasang pada GetPage AppRoutes.settings)
//   - settings_controller.dart
// ============================================================================

// Ambil GetX untuk class Bindings dan Get.lazyPut().
import 'package:get/get.dart';
// Ambil SettingsController yang akan didaftarkan.
import '../controllers/settings_controller.dart';

// Class SettingsBinding dijalankan otomatis oleh GetX ketika rute AppRoutes.settings diakses langsung.
class SettingsBinding extends Bindings {
  // Method dependencies: otomatis dipanggil GetX tepat sebelum SettingsView tampil di layar.
  @override
  void dependencies() {
    // Get.lazyPut = daftarkan resep pembuat SettingsController dulu; objeknya baru benar-benar dibuat saat SettingsView membutuhkannya (hemat RAM).
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
