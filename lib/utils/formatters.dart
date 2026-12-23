// ============================================================================
// KONSEP DASAR — APA ITU FORMATTER?
//   - Formatter adalah alat pengubah data mentah jadi tampilan yang enak dibaca manusia:
//     angka 50000 -> "Rp 50.000", tanggal 2026-12-22 -> "22 Des 2026", plus daftar kategori & ikonnya.
//   - Kata 'static' di sini artinya fungsinya bisa langsung dipanggil pakai AppFormatters.rupiah(...)
//     tanpa harus membuat objek baru dulu.
//
// RINGKASAN FILE: lib/utils/formatters.dart
// Peran: Kumpulan helper format Rupiah, Rupiah ringkas, tanggal Indonesia, serta daftar kategori + ikon + warnanya.
// Terhubung dengan:
//   - summary_card.dart, transaction_card.dart, income_expense_bar_chart.dart
//   - transaction_form_view.dart, transaction_history_view.dart, report_view.dart, csv_service.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Semua format Rupiah, tanggal, daftar kategori, ikon, dan warnanya dipusatkan di
//    file ini supaya seragam di kartu transaksi, dropdown form, dan grafik laporan."
// ============================================================================

// Ambil ikon (Icons) dan warna (Colors) bawaan Flutter.
import 'package:flutter/material.dart';
// Ambil alat format angka (NumberFormat) & tanggal (DateFormat) bahasa Indonesia.
import 'package:intl/intl.dart';

// Class AppFormatters berisi kumpulan fungsi static & daftar kategori agar konsisten di semua halaman.
class AppFormatters {
  // Fungsi rupiah: dipanggil di kartu saldo, kartu transaksi, laporan, dan tooltip grafik.
  // Menerima angka double amount (misal 50000), menghasilkan tulisan Rupiah Indonesia ("Rp 50.000").
  static String rupiah(double amount) {
    // NumberFormat.currency memformat angka menjadi teks mata uang sesuai aturan negara ('locale').
    return NumberFormat.currency(
      // 'id_ID' = kode bahasa (id) & negara (ID) Indonesia -> pemisah ribuan pakai titik (Rp 50.000), bukan koma Amerika (Rp 50,000).
      locale: 'id_ID',
      // Awalan simbol mata uang "Rp " yang ditempel di depan angka.
      symbol: 'Rp ',
      // decimalDigits: 0 menyembunyikan angka sen/koma desimal (,00) di belakang nominal Rupiah.
      decimalDigits: 0,
    ).format(amount);
  }

  // Fungsi rupiahRingkas: dipanggil di sisi kiri grafik batang (IncomeExpenseBarChart) biar label angka tidak kepanjangan.
  // Menerima angka double amount, menghasilkan teks pendek seperti "50rb", "1.5jt", atau "1.0M".
  static String rupiahRingkas(double amount) {
    // Cek dari angka paling besar dulu: jika >= 1 miliar, bagi 1 miliar & ambil 1 angka di belakang koma (toStringAsFixed(1)).
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1)}M';
    // Jika >= 1 juta, bagi 1 juta & tampilkan 1 angka desimal (contoh: 1.500.000 -> "1.5jt").
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}jt';
    // Jika >= 1 ribu, bagi 1.000 & bulatkan tanpa koma (contoh: 50.000 -> "50rb").
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}rb';
    }
    // Jika di bawah 1.000 -> ubah ke bilangan bulat (.toInt()) lalu jadi teks langsung (contoh: "500").
    return amount.toInt().toString();
  }

  // Fungsi tanggal: dipanggil di kartu transaksi, form transaksi, dan ekspor CSV.
  // Menerima objek DateTime, menghasilkan teks tanggal Indonesia (contoh: "22 Des 2026").
  static String tanggal(DateTime date) {
    // Pola 'dd' = tanggal 2 digit, 'MMM' = nama bulan singkat Indonesia ('id_ID'), 'yyyy' = tahun 4 digit.
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  // Daftar 6 pilihan kategori tetap untuk jenis Pengeluaran ('expense'); 'const' artinya isinya tidak berubah saat aplikasi jalan.
  static const List<String> expenseCategories = [
    // Pilihan pengeluaran 1: kebutuhan dapur sehari-hari.
    'Belanja Dapur',
    // Pilihan pengeluaran 2: tagihan utilitas rumah.
    'Listrik & Air',
    // Pilihan pengeluaran 3: sekolah, jajan, perlengkapan anak.
    'Kebutuhan Anak',
    // Pilihan pengeluaran 4: iuran arisan atau kegiatan sosial.
    'Arisan dan Sosial',
    // Pilihan pengeluaran 5: bensin, ojek online, parkir, dll.
    'Transportasi',
    // Pilihan pengeluaran 6: kategori cadangan untuk pengeluaran lain-lain.
    'Lainnya',
  ];

  // Daftar 4 pilihan kategori tetap untuk jenis Pemasukan ('income').
  static const List<String> incomeCategories = [
    // Pilihan pemasukan 1: uang belanja rutin bulanan.
    'Uang Bulanan',
    // Pilihan pemasukan 2: hasil jualan / usaha tambahan.
    'Usaha Sampingan',
    // Pilihan pemasukan 3: bonus kerja atau THR.
    'Bonus / THR',
    // Pilihan pemasukan 4: kategori cadangan untuk pemasukan lain-lain.
    'Lainnya',
  ];

  // Fungsi categoryIcon: dipanggil di TransactionCard, dropdown Form, dan ReportView.
  // Menerima nama kategori (String), menghasilkan gambar ikon (IconData) yang cocok.
  // Bahasa simpel: 'switch' itu seperti if-else beruntun untuk mencocokkan nama kategori dengan ikonnya.
  static IconData categoryIcon(String category) {
    switch (category) {
      // Pengeluaran
      case 'Belanja Dapur':
        return Icons.shopping_basket; // Ikon keranjang belanja
      case 'Listrik & Air':
        return Icons.bolt; // Ikon petir (listrik/tagihan)
      case 'Kebutuhan Anak':
        return Icons.child_care; // Ikon anak
      // Dua 'case' bertumpuk tanpa return artinya mendukung ejaan baru ('dan') maupun data lama ('&') supaya ikon tetap muncul.
      case 'Arisan dan Sosial':
      case 'Arisan & Sosial':
        return Icons.groups; // Ikon grup/kumpul orang
      case 'Transportasi':
        return Icons.directions_car; // Ikon mobil
      // Pemasukan
      case 'Uang Bulanan':
        return Icons.account_balance_wallet; // Ikon dompet
      case 'Usaha Sampingan':
        return Icons.storefront; // Ikon toko
      case 'Bonus / THR':
        return Icons.card_giftcard; // Ikon hadiah
      // Umum: kalau kategori 'Lainnya' atau ada nama lama yang tidak dikenali ('default'), pakai ikon kategori umum.
      case 'Lainnya':
      default:
        return Icons.category; // Ikon kategori umum
    }
  }

  // Fungsi categoryColor: dipanggil di kartu transaksi, dropdown Form, dan irisan PieChart ReportView.
  // Menerima nama kategori (String), menghasilkan warna khas (Color) yang selalu seragam di seluruh halaman.
  static Color categoryColor(String category) {
    switch (category) {
      // Warna oranye untuk Belanja Dapur.
      case 'Belanja Dapur':
        return Colors.orange;
      // Warna biru untuk tagihan Listrik & Air.
      case 'Listrik & Air':
        return Colors.blue;
      // Warna merah muda (pink) untuk Kebutuhan Anak.
      case 'Kebutuhan Anak':
        return Colors.pink;
      // Mendukung kedua ejaan 'Arisan dan Sosial' & 'Arisan & Sosial' dengan warna ungu.
      case 'Arisan dan Sosial':
      case 'Arisan & Sosial':
        return Colors.purple;
      // Warna biru tua (indigo) untuk Transportasi.
      case 'Transportasi':
        return Colors.indigo;
      // Warna hijau kebiruan (teal) untuk Uang Bulanan.
      case 'Uang Bulanan':
        return Colors.teal;
      // Warna hijau untuk Usaha Sampingan.
      case 'Usaha Sampingan':
        return Colors.green;
      // Warna kuning keemasan (amber) untuk Bonus / THR.
      case 'Bonus / THR':
        return Colors.amber;
      // Warna abu-abu kebiruan (blueGrey) untuk 'Lainnya' atau kategori yang tidak terdaftar ('default').
      case 'Lainnya':
      default:
        return Colors.blueGrey;
    }
  }
}
