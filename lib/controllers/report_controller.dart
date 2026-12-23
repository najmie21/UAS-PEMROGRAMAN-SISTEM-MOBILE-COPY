// ============================================================================
// KONSEP DASAR — APA ITU REPORT CONTROLLER?
//   - ReportController adalah "pengolah laporan" yang TIDAK menyimpan data transaksi sendiri,
//     melainkan meminjam daftar transaksi langsung dari TransactionController via Get.find().
//   - Tugasnya menyaring transaksi sesuai bulan yang dipilih, menjumlahkan total per kategori
//     untuk 2 grafik lingkaran (PieChart), dan menjalankan tombol Ekspor CSV.
//
// RINGKASAN FILE: lib/controllers/report_controller.dart
// Peran: Mengolah data laporan bulanan (filter bulan, agregasi kategori, dan ekspor CSV).
// Terhubung dengan:
//   - home_binding.dart & report_binding.dart (mendaftarkan ReportController)
//   - transaction_controller.dart (sumber daftar transaksi)
//   - csv_service.dart (membuat & membagikan file CSV)
//   - report_view.dart (menampilkan 2 PieChart & tombol ganti bulan / ekspor CSV)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "ReportController mengambil data dari TransactionController, menyaringnya sesuai
//    bulan yang dipilih (selectedMonth), lalu mengelompokkan total tiap kategori untuk
//    2 PieChart (pengeluaran & pemasukan) serta ekspor CSV."
// ============================================================================

// Ambil GetX untuk GetxController, .obs, Get.find(), dan Get.snackbar().
import 'package:get/get.dart';
// Ambil intl untuk mengubah bulan terpilih menjadi tulisan Indonesia ("Desember 2026").
import 'package:intl/intl.dart';
// Ambil cetakan TransactionModel.
import '../models/transaction_model.dart';
// Ambil CsvService untuk membuat & membagikan file CSV.
import '../services/csv_service.dart';
// Ambil TransactionController sebagai sumber data transaksi.
import 'transaction_controller.dart';

// Class ReportController menyaring transaksi per bulan dan menghitung total tiap kategori untuk PieChart.
class ReportController extends GetxController {
  // Pinjam instance TransactionController yang sudah hidup di GetX supaya data laporan selalu sinkron dengan Beranda.
  final TransactionController _txC = Get.find<TransactionController>();
  // Bulan & tahun yang sedang dilihat di tab Laporan (bawaannya bulan sekarang; .obs otomatis menggambar ulang grafik saat berubah).
  var selectedMonth = DateTime(DateTime.now().year, DateTime.now().month).obs;

  // Getter monthlyTransactions: saring transaksi dari _txC yang tahun & bulannya cocok dengan selectedMonth.
  List<TransactionModel> get monthlyTransactions => _txC.transactions.where((t) {
        // Cocokkan keduanya (tahun DAN bulan) agar Januari 2025 tidak ikut terhitung di Januari 2026.
        return t.date.year == selectedMonth.value.year &&
            t.date.month == selectedMonth.value.month;
      }).toList(); // .toList() mengubah hasil saringan menjadi List siap pakai.

  // Getter expenseByCategory: mengelompokkan & menjumlahkan total PENGELUARAN per kategori (bahan PieChart 1).
  // Contoh hasil Map: {'Belanja Dapur': 150000.0, 'Transportasi': 50000.0}.
  Map<String, double> get expenseByCategory {
    // Siapkan Map kosong: key = nama kategori (String), value = total uang (double).
    final map = <String, double>{};
    // Looping hanya transaksi bulan ini yang bertipe 'expense' (pengeluaran).
    for (final tx in monthlyTransactions.where((t) => t.type == 'expense')) {
      // Ambil total sementara kategori itu ('?? 0' jika kategori baru muncul pertama kali), lalu tambahkan tx.amount.
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    return map;
  }

  // Getter incomeByCategory: mengelompokkan & menjumlahkan total PEMASUKAN per kategori (bahan PieChart 2).
  Map<String, double> get incomeByCategory {
    // Siapkan Map kosong: key = nama kategori, value = total nominal.
    final map = <String, double>{};
    // Looping hanya transaksi bulan ini yang bertipe 'income' (pemasukan).
    for (final tx in monthlyTransactions.where((t) => t.type == 'income')) {
      // Tambahkan tx.amount ke akumulasi kategori yang sesuai.
      map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
    }
    return map;
  }

  // Getter monthLabel: ubah selectedMonth jadi nama bulan penuh bahasa Indonesia (contoh: "Desember 2026").
  String get monthLabel =>
      DateFormat('MMMM yyyy', 'id_ID').format(selectedMonth.value);

  // Fungsi changeMonth: dipanggil saat tombol panah kiri (-1) atau kanan (+1) di halaman Laporan diklik.
  // Kelebihan constructor DateTime: bulan 13 otomatis naik jadi Januari tahun depan, bulan 0 mundur ke Desember tahun lalu.
  void changeMonth(int offset) {
    selectedMonth.value =
        DateTime(selectedMonth.value.year, selectedMonth.value.month + offset);
  }

  // Fungsi exportCsv: dipanggil saat user menekan ikon Download di pojok kanan atas halaman Laporan.
  // Mengecek apakah bulan ini punya transaksi; jika ada, serahkan ke CsvService untuk membuat & membagikan file .csv.
  Future<void> exportCsv() async {
    // Pengaman: kalau di bulan tersebut belum ada catatan sama sekali, beri peringatan dan batalkan ekspor.
    if (monthlyTransactions.isEmpty) {
      Get.snackbar(
        'Data Kosong',
        'Tidak ada transaksi di bulan $monthLabel untuk diekspor.',
      );
      return;
    }
    // Ekspor file CSV; spasi di nama bulan diganti garis bawah '_' (contoh: "Desember_2026") agar aman sebagai nama file.
    await CsvService.exportAndShare(
      monthlyTransactions,
      monthLabel.replaceAll(' ', '_'),
    );
  }
}
