// ============================================================================
// KONSEP DASAR — APA ITU CALLBACK (onTap)?
//   - TransactionCard cuma bertugas menggambar 1 baris kartu transaksi (ikon, judul, tanggal, nominal).
//   - Saat kartu diketuk, kartu ini tidak pindah halaman sendiri, melainkan memanggil fungsi 'onTap'
//     yang dikirim dari halaman induknya (Beranda/Riwayat) untuk membuka halaman Edit/Hapus.
//
// RINGKASAN FILE: lib/views/widgets/transaction_card.dart
// Peran: Kartu tampilan 1 baris catatan transaksi (ikon kategori, judul, kategori + tanggal, & nominal berwarna).
// Terhubung dengan:
//   - home_view.dart & transaction_history_view.dart (menampilkan daftar transaksi)
//   - transaction_model.dart, app_theme.dart, formatters.dart, custom_text.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Widget ini menggambar 1 baris kartu transaksi (ikon kategori di kiri, judul &
//    tanggal di tengah, nominal hijau '+' atau merah '-' di kanan). Saat diketuk,
//    memicu onTap untuk masuk ke halaman Edit/Hapus."
// ============================================================================

// Ambil alat tampilan Flutter (Container, Material, InkWell, Row, Column, Icon).
import 'package:flutter/material.dart';
// Ambil model data transaksi.
import '../../models/transaction_model.dart';
// Ambil warna pemasukan (hijau) & pengeluaran (merah).
import '../../utils/app_theme.dart';
// Ambil helper format Rupiah, tanggal, ikon kategori, & warna kategori.
import '../../utils/formatters.dart';
// Ambil widget teks DM Sans.
import 'custom_text.dart';

// Class TransactionCard menampilkan ringkasan 1 transaksi yang bisa diketuk untuk edit/hapus.
class TransactionCard extends StatelessWidget {
  // Objek data 1 transaksi lengkap (judul, nominal, jenis, kategori, tanggal).
  final TransactionModel tx; // Data 1 transaksi yang akan ditampilkan
  // VoidCallback = fungsi tanpa parameter & tanpa nilai balik; dijalankan saat kartu ini diketuk user.
  final VoidCallback onTap;  // Aksi yang dijalankan saat kartu diketuk (buka form edit)

  // Constructor: mewajibkan pemanggil (HomeView / TransactionHistoryView) mengirim tx dan onTap.
  const TransactionCard({
    super.key,
    required this.tx,
    required this.onTap,
  });

  // Method build: menyusun kotak putih berbatas tipis berisi ikon kategori di kiri, info di tengah, & nominal di kanan.
  @override
  Widget build(BuildContext context) {
    // Cek true/false apakah transaksi ini pemasukan ('income') untuk menentukan warna hijau/merah & tanda '+'/'-'.
    final isIncome = tx.type == 'income';
    // Ambil warna khas dari AppFormatters berdasarkan nama kategori transaksi (misal Belanja Dapur -> oranye).
    final catColor = AppFormatters.categoryColor(tx.category);
    // Format nominal ke Rupiah lalu hapus spasi setelah "Rp" memakai RegExp(r'\s+') agar hemat ruang (contoh: "Rp50.000").
    final amountText =
        AppFormatters.rupiah(tx.amount).replaceAll(RegExp(r'\s+'), '');

    // Container luar membentuk kotak kartu putih dengan jarak 10 piksel ke kartu di bawahnya.
    return Container(
      // Beri jarak bawah 10 piksel antar kartu transaksi.
      margin: const EdgeInsets.only(bottom: 10),
      // Dekorasi kotak putih bersudut membulat 14 piksel dengan garis pinggir tipis abu-kehijauan.
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6ECEA)),
      ),
      // Material transparan + InkWell diperlukan supaya efek riak air (ripple) saat kartu diketuk terlihat rapi di atas Container.
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        // InkWell membuat seluruh area kartu bisa diketuk dan memotong efek ripple mengikuti sudut radius 14.
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          // Saat diketuk, panggil fungsi onTap kiriman dari halaman induk (buka form mode Edit).
          onTap: onTap,
          child: Padding(
            // Ruang dalam kartu: kiri-kanan 12, atas-bawah 10 piksel.
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            // Row menyusun 3 bagian secara mendatar: [Ikon] [Judul & Tanggal] [Nominal].
            child: Row(
              children: [
                // KIRI: Kotak persegi 44x44 berisi ikon kategori dengan latar warna transparan lembut (alpha 0.14 = 14%).
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    // Warnai latar dengan versi sangat tipis dari warna kategori.
                    color: catColor.withValues(alpha: 0.14),
                    // Sudut membulat 12 piksel untuk kotak ikon.
                    borderRadius: BorderRadius.circular(12),
                  ),
                  // Ambil ikon kategori yang cocok dari AppFormatters.
                  child: Icon(
                    AppFormatters.categoryIcon(tx.category),
                    color: catColor,
                    size: 22,
                  ),
                ),
                // Jarak mendatar 12 piksel antara kotak ikon dan bagian teks.
                const SizedBox(width: 12),
                // TENGAH: Expanded memaksa bagian judul mengambil sisa ruang tengah saja agar tidak menabrak angka nominal di kanan.
                Expanded(
                  child: Column(
                    // Ratakan judul dan baris kategori/tanggal ke sisi kiri.
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // MainAxisSize.min membuat tinggi Column rapat pas dengan isi teksnya.
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Judul transaksi; maxLines: 1 + ellipsis memotong teks panjang jadi "..." agar kartu tetap rapi.
                      CustomText(
                        tx.title,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Jarak tipis 3 piksel antara judul dan subjudul.
                      const SizedBox(height: 3),
                      // Subjudul gabungan: "Nama Kategori • Tanggal Indonesia" (contoh: "Belanja Dapur • 22 Des 2026").
                      CustomText(
                        '${tx.category} • ${AppFormatters.tanggal(tx.date)}',
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Jarak mendatar 10 piksel antara area judul dan nominal di kanan.
                const SizedBox(width: 10),
                // KANAN: Nominal uang; tanda '+' & warna hijau jika pemasukan, tanda '-' & warna merah jika pengeluaran.
                CustomText(
                  '${isIncome ? '+' : '-'}$amountText',
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: isIncome ? AppTheme.income : AppTheme.expense,
                  maxLines: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
