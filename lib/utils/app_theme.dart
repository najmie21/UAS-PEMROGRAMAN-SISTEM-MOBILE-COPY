// ============================================================================
// KONSEP DASAR — APA ITU UTILS & THEME?
//   - Utils (Utilities) itu "kotak perkakas" berisi alat bantu yang dipakai ramai-ramai banyak halaman.
//   - AppTheme menyimpan identitas warna & font aplikasi (hijau toska Homely & font DM Sans)
//     di satu tempat, jadi kalau mau ganti warna tema cukup ubah di 1 file ini saja.
//
// RINGKASAN FILE: lib/utils/app_theme.dart
// Peran: Menyimpan palet warna resmi Homely dan konfigurasi tema global Material 3 + font DM Sans.
// Terhubung dengan:
//   - main.dart (dipasang ke theme: AppTheme.lightTheme)
//   - hampir semua file di views/, views/widgets/, dan transaction_controller.dart
// ============================================================================

// Ambil alat tampilan bawaan Flutter (warna, tema, AppBar, dll).
import 'package:flutter/material.dart';
// Ambil google_fonts untuk memasang jenis huruf DM Sans.
import 'package:google_fonts/google_fonts.dart';

// Class AppTheme menyimpan daftar warna resmi & paket tema agar desain seluruh aplikasi seragam.
class AppTheme {
  // Warna utama aplikasi Homely (hex 0xFF2E7D6F = hijau toska lembut) -> '0xFF' artinya warna penuh tanpa transparan.
  static const Color primary = Color(0xFF2E7D6F); // Hijau toska lembut
  // Warna hijau tua (hex 0xFF2E7D32) -> khusus angka dan grafik batang uang masuk (pemasukan).
  static const Color income = Color(0xFF2E7D32);  // Hijau pemasukan
  // Warna merah (hex 0xFFC62828) -> khusus angka uang keluar (pengeluaran), tombol hapus, dan pesan error.
  static const Color expense = Color(0xFFC62828); // Merah pengeluaran
  // Warna latar belakang semua halaman (hex 0xFFF6F8F7 = putih agak kehijauan sangat lembut biar nyaman di mata).
  static const Color background = Color(0xFFF6F8F7);

  // Getter lightTheme: dipanggil sekali di main.dart untuk menerapkan tema ke seluruh aplikasi.
  // Bahasa simpel: paket aturan tampilan global (warna, latar belakang, huruf DM Sans, & kepala halaman).
  static ThemeData get lightTheme => ThemeData(
        // Pakai gaya desain Flutter versi terbaru (Material 3) biar tombol, kartu, & dialog kelihatan modern.
        useMaterial3: true,
        // Minta Flutter otomatis membuat palet warna turunan (efek klik, bayangan, sorotan) dari warna utama primary.
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        // Semua layar (Scaffold) otomatis memakai warna latar belakang background di atas.
        scaffoldBackgroundColor: background,
        // Semua tulisan bawaan Flutter otomatis memakai jenis huruf DM Sans dari Google Fonts.
        fontFamily: GoogleFonts.dmSans().fontFamily,
        // Aturan default kepala halaman (bar paling atas / AppBar) di semua layar:
        appBarTheme: const AppBarTheme(
          // Warna latar bar atas hijau toska utama.
          backgroundColor: primary,
          // Warna judul & ikon tombol kembali putih agar kontras.
          foregroundColor: Colors.white,
          // Posisikan judul AppBar rata tengah.
          centerTitle: true,
        ),
      );
}
