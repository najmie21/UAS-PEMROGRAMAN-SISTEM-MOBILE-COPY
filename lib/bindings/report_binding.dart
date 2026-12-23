// ============================================================================
// KONSEP DASAR — APA ITU REPORT BINDING?
//   - Binding adalah "pendaftar controller" di GetX.
//   - ReportBinding khusus menyiapkan ReportController secara otomatis jika halaman Laporan
//     ('/report') dibuka langsung melalui rute, bukan dari tab navbar HomeView.
//
// RINGKASAN FILE: lib/bindings/report_binding.dart
// Peran: Menyiapkan ReportController untuk rute '/report'.
// Terhubung dengan:
//   - app_pages.dart (dipasang pada GetPage AppRoutes.report)
//   - report_controller.dart
// ============================================================================

// Ambil GetX untuk class Bindings dan Get.lazyPut().
import 'package:get/get.dart';
// Ambil ReportController yang akan didaftarkan.
import '../controllers/report_controller.dart';

// Class ReportBinding dijalankan otomatis oleh GetX ketika rute AppRoutes.report diakses langsung.
class ReportBinding extends Bindings {
  // Method dependencies: otomatis dipanggil GetX tepat sebelum ReportView tampil di layar.
  @override
  void dependencies() {
    // Get.lazyPut = daftarkan resep pembuat ReportController dulu; objeknya baru benar-benar dibuat saat ReportView membutuhkannya (hemat RAM).
    Get.lazyPut<ReportController>(() => ReportController());
  }
}
