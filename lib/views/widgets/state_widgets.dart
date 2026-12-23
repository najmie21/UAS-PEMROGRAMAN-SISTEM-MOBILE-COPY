// ============================================================================
// KONSEP DASAR — APA ITU UI STATE (LOADING, KOSONG, ERROR)?
//   - Aplikasi yang baik harus selalu memberi tahu user apa yang sedang terjadi di layar:
//     lagi mengambil data (Loading), datanya masih kosong (Empty), atau gagal memuat (Error + Coba Lagi).
//   - Ketiga tampilan itu dipisah di file ini agar bisa dipakai ulang di Beranda, Riwayat, dan Laporan.
//
// RINGKASAN FILE: lib/views/widgets/state_widgets.dart
// Peran: Menyediakan 3 widget status layar (LoadingStateWidget, EmptyStateWidget, ErrorStateWidget).
// Terhubung dengan:
//   - home_view.dart, transaction_history_view.dart, report_view.dart
//   - custom_text.dart (tampilan huruf DM Sans)
// ============================================================================

// Ambil alat tampilan Flutter (Center, Column, CircularProgressIndicator, Icon, ElevatedButton).
import 'package:flutter/material.dart';
// Ambil CustomText untuk gaya huruf DM Sans.
import 'custom_text.dart';

// 1. LoadingStateWidget: tampil di tengah layar saat aplikasi lagi mengambil data (lingkaran muter + pesan).
class LoadingStateWidget extends StatelessWidget {
  // Teks pesan di bawah lingkaran loading.
  final String message; // Pesan di bawah lingkaran loading (bawaan: 'Memuat data...')
  // Constructor dengan nilai default 'Memuat data...' jika pemanggil tidak mengirim teks khusus.
  const LoadingStateWidget({super.key, this.message = 'Memuat data...'});

  // Method build: merender lingkaran loading berputar + tulisan pesan di tengah layar.
  @override
  Widget build(BuildContext context) {
    // Center menempatkan isi tepat di tengah layar (vertikal & horizontal).
    return Center(
      child: Column(
        // MainAxisSize.min membuat tinggi kolom hanya sebesar isinya sehingga posisinya benar-benar di tengah.
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lingkaran putar bawaan Flutter sebagai tanda proses sedang berjalan.
          const CircularProgressIndicator(),
          // Jarak vertikal 12 piksel antara lingkaran dan teks.
          const SizedBox(height: 12),
          // Tampilkan pesan loading memakai font DM Sans.
          CustomText(message),
        ],
      ),
    );
  }
}

// 2. EmptyStateWidget: tampil saat belum ada transaksi atau hasil filter masih kosong.
class EmptyStateWidget extends StatelessWidget {
  // Pesan ajakan/info kosong yang wajib dikirim dari halaman pemanggil ('required').
  final String message; // Pesan ajakan/info kosong yang wajib dikirim dari halaman pemanggil
  const EmptyStateWidget({super.key, required this.message});

  // Method build: merender ikon struk abu-abu besar + teks pesan rata tengah.
  @override
  Widget build(BuildContext context) {
    // Center menempatkan seluruh tampilan kosong di tengah ruang yang tersedia.
    return Center(
      // Padding 24 piksel mencegah teks menyentuh tepi kiri/kanan layar.
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          // Tinggi kolom rapat mengikuti isinya.
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon struk belanja besar warna abu-abu sebagai simbol "belum ada catatan".
            const Icon(Icons.receipt_long, size: 64, color: Colors.grey),
            // Jarak vertikal 12 piksel ke teks pesan.
            const SizedBox(height: 12),
            // Teks keterangan kosong rata tengah warna abu-abu lembut.
            CustomText(
              message,
              textAlign: TextAlign.center,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

// 3. ErrorStateWidget: tampil jika gagal memuat data, lengkap dengan tombol "Coba Lagi".
class ErrorStateWidget extends StatelessWidget {
  // Teks penyebab gagal yang ditampilkan ke user.
  final String message;      // Pesan penjelasan gagal
  // Fungsi yang akan dipanggil ulang saat user menekan tombol "Coba Lagi" (biasanya loadTransactions).
  final VoidCallback onRetry;// Fungsi yang dijalankan saat tombol "Coba Lagi" diklik (biasanya loadTransactions)
  // Constructor: mewajibkan kedua parameter message & onRetry diisi.
  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  // Method build: merender ikon wifi mati merah + pesan gagal + tombol Coba Lagi.
  @override
  Widget build(BuildContext context) {
    // Center menempatkan blok pesan error di tengah layar.
    return Center(
      // Padding 24 piksel agar pesan error yang agak panjang tidak menempel pinggir layar.
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          // Tinggi kolom pas mengikuti isinya.
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ikon Wi-Fi terputus warna merah sebagai penanda visual gagal terhubung/memuat.
            const Icon(Icons.wifi_off, size: 64, color: Colors.redAccent),
            // Jarak vertikal 12 piksel.
            const SizedBox(height: 12),
            // Pesan penjelasan error rata tengah.
            CustomText(
              message,
              textAlign: TextAlign.center,
            ),
            // Jarak vertikal 12 piksel sebelum tombol.
            const SizedBox(height: 12),
            // Tombol "Coba Lagi": saat diklik memanggil fungsi onRetry kiriman dari halaman induk.
            ElevatedButton(
              onPressed: onRetry,
              child: const CustomText(
                'Coba Lagi',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
