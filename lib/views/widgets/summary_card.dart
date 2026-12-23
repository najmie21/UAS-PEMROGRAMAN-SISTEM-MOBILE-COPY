// ============================================================================
// KONSEP DASAR — APA ITU STATELESS WIDGET?
//   - StatelessWidget adalah potongan tampilan yang "pasif" (tidak mengubah data sendiri);
//     dia cuma menerima 3 angka dari luar (balance, income, expense) lalu menggambarnya jadi kartu saldo.
//   - Angkanya tetap berubah otomatis karena HomeView membungkus SummaryCard di dalam Obx().
//
// RINGKASAN FILE: lib/views/widgets/summary_card.dart
// Peran: Kartu hijau toska di paling atas Beranda yang menampilkan Sisa Saldo, Pemasukan, dan Pengeluaran.
// Terhubung dengan:
//   - home_view.dart (mengirim angka dari TransactionController)
//   - app_theme.dart, formatters.dart, custom_text.dart
// ============================================================================

// Ambil alat tampilan Flutter (Card, Padding, Column, Row, Icon).
import 'package:flutter/material.dart';
// Ambil warna utama Homely (AppTheme.primary).
import '../../utils/app_theme.dart';
// Ambil formatter Rupiah (AppFormatters.rupiah).
import '../../utils/formatters.dart';
// Ambil widget teks DM Sans.
import 'custom_text.dart';

// Class SummaryCard menggambar kartu saldo utama berwarna hijau toska.
class SummaryCard extends StatelessWidget {
  // Nominal sisa saldo (total pemasukan dikurangi total pengeluaran).
  final double balance; // Sisa saldo (pemasukan - pengeluaran)
  // Nominal total seluruh uang masuk.
  final double income;  // Total uang masuk
  // Nominal total seluruh uang keluar.
  final double expense; // Total uang keluar

  // Constructor: mewajibkan 3 angka dikirim dari HomeView saat membuat SummaryCard.
  const SummaryCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  // Method build: menggambar kotak kartu hijau dengan angka saldo besar di atas & pemasukan/pengeluaran di bawah.
  @override
  Widget build(BuildContext context) {
    // Card adalah kotak Material yang otomatis memiliki sedikit bayangan halus.
    return Card(
      // Warna latar hijau toska utama aplikasi Homely.
      color: AppTheme.primary,
      // Sudut kartu dibulatkan sebesar 16 piksel.
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        // Ruang kosong dalam kartu 20 piksel di seluruh sisi agar isi tidak mepet pinggir.
        padding: const EdgeInsets.all(20),
        // Column menyusun label saldo, angka saldo besar, dan baris pemasukan/pengeluaran dari atas ke bawah.
        child: Column(
          // Ratakan semua teks ke sisi kiri.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label kecil di atas angka saldo dengan warna putih agak lembut (white70).
            const CustomText(
              'Sisa Saldo Homely',
              color: Colors.white70,
            ),
            // Jarak vertikal tipis 6 piksel antara label dan angka saldo.
            const SizedBox(height: 6),
            // Format angka balance jadi Rupiah Indonesia ("Rp 50.000") dengan huruf besar 26px & tebal.
            CustomText(
              AppFormatters.rupiah(balance),
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
            // Jarak vertikal 16 piksel ke baris ringkasan bawah.
            const SizedBox(height: 16),
            // Row meletakkan info Pemasukan di kiri dan Pengeluaran di kanan (spaceBetween).
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Info kiri: panah ke bawah (uang masuk ke dompet).
                _miniInfo('Pemasukan', income, Icons.arrow_downward),
                // Info kanan: panah ke atas (uang keluar dari dompet).
                _miniInfo('Pengeluaran', expense, Icons.arrow_upward),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper _miniInfo: menggambar 1 blok info kecil berisi ikon panah di kiri + label & nominal Rupiah di kanan.
  // Dipisah menjadi helper supaya kita tidak perlu menulis kode Row+Column yang sama dua kali.
  Widget _miniInfo(String label, double value, IconData icon) {
    return Row(
      children: [
        // Ikon panah putih kecil (18 piksel).
        Icon(icon, color: Colors.white, size: 18),
        // Jarak mendatar 6 piksel antara ikon dan teks.
        const SizedBox(width: 6),
        // Column menumpuk label ("Pemasukan"/"Pengeluaran") di atas angka Rupiah-nya.
        Column(
          // Ratakan label dan angka ke sisi kiri.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label kecil putih agak transparan.
            CustomText(
              label,
              color: Colors.white70,
              fontSize: 12,
            ),
            // Angka nominal Rupiah putih agak tebal.
            CustomText(
              AppFormatters.rupiah(value),
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ],
    );
  }
}
