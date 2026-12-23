// ============================================================================
// KONSEP DASAR — APA ITU WIDGET REUSABLE?
//   - Widget reusable itu ibarat "potongan lego" buatan sendiri yang dipakai berulang di banyak halaman
//     supaya kita tidak perlu menulis kode yang sama berulang-ulang.
//   - CustomText membungkus Text() biasa agar semua tulisan di aplikasi otomatis memakai huruf DM Sans.
//
// RINGKASAN FILE: lib/views/widgets/custom_text.dart
// Peran: Pembungkus Text dengan font DM Sans yang rapi dan seragam.
// Terhubung dengan:
//   - Hampir seluruh halaman di views/ dan widget lain di views/widgets/
// ============================================================================

// Ambil alat tampilan dasar Flutter (StatelessWidget, Text, FontWeight, Color, TextAlign, TextOverflow).
import 'package:flutter/material.dart';
// Ambil google_fonts untuk memakai jenis huruf DM Sans.
import 'package:google_fonts/google_fonts.dart';

// Class CustomText dipakai pengganti Text() biasa biar cukup tulis CustomText('Homely') tanpa nulis GoogleFonts berkali-kali.
class CustomText extends StatelessWidget {
  final String text;          // Isi tulisannya yang mau ditampilkan
  final double fontSize;      // Ukuran huruf (bawaan 14)
  final FontWeight fontWeight;// Ketebalan huruf (bawaan normal / biasa)
  final Color? color;         // Warna huruf opsional (tanda '?' = boleh null; kalau kosong ikut warna tema)
  final TextAlign? textAlign; // Perataan teks opsional (kiri / tengah / kanan)
  final int? maxLines;        // Batas maksimal jumlah baris (mencegah teks luber / overflow)
  final TextOverflow? overflow; // Cara memotong teks kalau kepanjangan (misal jadi "...")

  // Constructor CustomText: parameter pertama 'this.text' wajib diisi tanpa nama;
  // parameter di dalam kurung kurawal '{...}' bersifat opsional dengan nilai bawaan.
  const CustomText(
    this.text, {
    // super.key adalah identitas widget bagi Flutter.
    super.key,
    // Ukuran huruf default 14 piksel jika tidak disebutkan.
    this.fontSize = 14,
    // Ketebalan default normal (tidak bold).
    this.fontWeight = FontWeight.normal,
    // Warna, perataan, batas baris, dan overflow boleh kosong (null).
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  // Method build: menggambar widget Text bawaan Flutter yang gayanya sudah otomatis diberi font DM Sans.
  @override
  Widget build(BuildContext context) {
    return Text(
      // Isi tulisan yang ditampilkan.
      text,
      // Teruskan pengaturan rata teks (kiri/tengah/kanan).
      textAlign: textAlign,
      // Teruskan batas maksimal baris (misal 1 baris pada kartu transaksi).
      maxLines: maxLines,
      // Teruskan perilaku pemotongan teks kepanjangan (misal TextOverflow.ellipsis = "...").
      overflow: overflow,
      // Terapkan jenis huruf DM Sans dari package google_fonts beserta ukuran, ketebalan, & warnanya.
      style: GoogleFonts.dmSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      ),
    );
  }
}
