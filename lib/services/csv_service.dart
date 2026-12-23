// ============================================================================
// KONSEP DASAR — APA ITU CSV?
//   - CSV (Comma-Separated Values) adalah file teks tabel sederhana di mana tiap kolom dipisahkan koma.
//   - File CSV bisa langsung dibuka di Microsoft Excel atau Google Sheets. Di sini file dibuat sementara
//     di folder cache HP lalu langsung dibagikan lewat menu Share (WhatsApp, Gmail, Drive, dll).
//
// RINGKASAN FILE: lib/services/csv_service.dart
// Peran: Mengubah daftar transaksi bulanan menjadi file CSV dan membuka menu bagikan (Share) di Android.
// Terhubung dengan:
//   - report_controller.dart (memanggil CsvService.exportAndShare saat tombol Download di Laporan ditekan)
//   - transaction_model.dart & formatters.dart (sumber data transaksi & format tanggal)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "CsvService mengubah list transaksi menjadi file CSV, menyimpannya ke folder cache
//    sementara HP (getTemporaryDirectory) agar tidak butuh izin storage rumit, lalu
//    membuka menu bagikan Android lewat share_plus."
// ============================================================================

// Ambil dart:io untuk membuat dan menulis File di penyimpanan HP.
import 'dart:io';
// Ambil csv untuk mengubah susunan baris tabel menjadi teks CSV (dipisah koma).
import 'package:csv/csv.dart';
// Ambil path_provider untuk mencari folder penyimpanan sementara (cache) milik aplikasi.
import 'package:path_provider/path_provider.dart';
// Ambil share_plus untuk memunculkan menu Bagikan (Share Sheet) bawaan Android.
import 'package:share_plus/share_plus.dart';
// Ambil TransactionModel sebagai tipe daftar transaksi yang diekspor.
import '../models/transaction_model.dart';
// Ambil AppFormatters untuk memformat tanggal ke bahasa Indonesia.
import '../utils/formatters.dart';

// Class CsvService bertugas mengekspor laporan keuangan bulanan ke file .csv lalu membagikannya.
class CsvService {
  // Fungsi exportAndShare: dipanggil ReportController.exportCsv() saat user menekan ikon Download di Laporan.
  // Menerima List<TransactionModel> list (transaksi bulan terpilih) & String monthLabel (contoh: "Desember_2026").
  static Future<void> exportAndShare(List<TransactionModel> list, String monthLabel) async {
    // 1. Siapkan data tabel 2 dimensi (<List<dynamic>> = tiap baris boleh berisi campur String & int).
    final rows = <List<dynamic>>[
      // Baris paling atas adalah judul kolom (header) di Excel / Google Sheets.
      ['Tanggal', 'Judul', 'Tipe', 'Kategori', 'Nominal', 'Catatan'],
      // Spread operator '...' membongkar hasil .map() agar setiap transaksi menjadi 1 baris tabel baru.
      ...list.map((t) => [
            // Kolom 1: tanggal format Indonesia (contoh: "22 Des 2026").
            AppFormatters.tanggal(t.date),
            // Kolom 2: nama/judul transaksi.
            t.title,
            // Kolom 3: ubah kode internal 'income'/'expense' menjadi bahasa Indonesia agar mudah dibaca.
            t.type == 'income' ? 'Pemasukan' : 'Pengeluaran',
            // Kolom 4: nama kategori transaksi.
            t.category,
            // Kolom 5: ubah ke bilangan bulat (.toInt()) agar mudah dihitung pakai rumus SUM di Excel.
            t.amount.toInt(),
            // Kolom 6: catatan tambahan (kosong jika tidak diisi).
            t.note,
          ]),
    ];

    // 2. Ubah susunan List baris-baris menjadi satu teks panjang berformat CSV (otomatis memberi tanda koma & kutip jika ada koma di teks).
    final csvData = const ListToCsvConverter().convert(rows);
    // 3. Cari folder sementara/cache milik aplikasi (kelebihannya: tidak butuh izin akses penyimpanan HP di Android terbaru).
    final dir = await getTemporaryDirectory();
    // Siapkan jalur file dengan nama dinamis sesuai bulan laporan (contoh: Laporan_Homely_Desember_2026.csv).
    final file = File('${dir.path}/Laporan_Homely_$monthLabel.csv');
    // Tulis seluruh isi teks CSV ke dalam file tersebut di penyimpanan HP.
    await file.writeAsString(csvData);

    // 4. Buka menu Bagikan bawaan HP (Share Sheet) agar user bisa mengirim file ke WhatsApp, Email, Drive, dll.
    await SharePlus.instance.share(
    // Parameter paket share_plus terbaru dibungkus di ShareParams.
    ShareParams(
    // Lampirkan file CSV yang baru dibuat sebagai XFile.
    files: [XFile(file.path)],
    // Teks pengantar otomatis saat file dibagikan.
    text: 'Laporan Keuangan Homely ($monthLabel)',
  ),
);
  }
}
