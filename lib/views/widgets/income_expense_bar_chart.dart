// ============================================================================
// KONSEP DASAR — APA ITU BAR CHART (fl_chart)?
//   - Bar Chart adalah grafik batang (2 tiang) di Beranda untuk membandingkan total
//     uang masuk (batang hijau) dan uang keluar (batang merah) dalam sekali lihat.
//   - Grafik ini memakai package fl_chart dan mendukung sentuhan (balon tooltip nominal Rp).
//
// RINGKASAN FILE: lib/views/widgets/income_expense_bar_chart.dart
// Peran: Widget grafik batang perbandingan total Pemasukan vs Pengeluaran di Beranda.
// Terhubung dengan:
//   - home_view.dart (mengirim controller.totalIncome & controller.totalExpense)
//   - app_theme.dart, formatters.dart, custom_text.dart, dan package fl_chart
// ============================================================================

// Ambil komponen BarChart dari package fl_chart.
import 'package:fl_chart/fl_chart.dart';
// Ambil alat tampilan Flutter (Card, Padding, Column, SizedBox, Colors).
import 'package:flutter/material.dart';
// Ambil warna income (hijau) & expense (merah).
import '../../utils/app_theme.dart';
// Ambil formatter Rupiah penuh (untuk balon sentuh) & Rupiah ringkas (untuk label angka di sisi kiri).
import '../../utils/formatters.dart';
// Ambil widget teks DM Sans.
import 'custom_text.dart';

// Class IncomeExpenseBarChart menampilkan 2 batang: index 0 = Pemasukan (hijau), index 1 = Pengeluaran (merah).
class IncomeExpenseBarChart extends StatelessWidget {
  // Total uang masuk yang menentukan tinggi batang hijau.
  final double income;  // Tinggi batang Pemasukan
  // Total uang keluar yang menentukan tinggi batang merah.
  final double expense; // Tinggi batang Pengeluaran

  // Constructor: menerima angka income & expense wajib dari HomeView.
  const IncomeExpenseBarChart({
    // super.key adalah identitas widget bagi Flutter.
    super.key,
    // 'required' memaksa pemanggil wajib mengirim nilai income & expense.
    required this.income,
    required this.expense,
  });

  // Method build: menghitung batas atas grafik (maxY) lalu merender Card berisi BarChart interaktif.
  @override
  Widget build(BuildContext context) {
    // Cari nilai paling tinggi di antara pemasukan dan pengeluaran menggunakan operator ternary (kondisi ? benar : salah).
    final maxVal = income > expense ? income : expense;
    // Tambahkan ruang kosong 25% di atas batang tertinggi (* 1.25) agar ujung batang tidak mentok atap grafik.
    // Jika keduanya masih 0 (user belum mencatat apa pun), pakai skala 100.000 supaya sumbu grafik tetap normal & tidak error.
    final maxY = maxVal == 0 ? 100000.0 : maxVal * 1.25;

    // Card membungkus grafik di dalam kotak putih bersudut membulat.
    return Card(
      // Sudut kartu membulat 16 piksel.
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        // Ruang kosong dalam kartu 16 piksel di seluruh sisi.
        padding: const EdgeInsets.all(16),
        child: Column(
          // Ratakan judul grafik ke sisi kiri.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul di bagian atas kartu grafik.
            const CustomText(
              'Grafik Pemasukan & Pengeluaran',
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
            // Jarak vertikal 16 piksel antara judul dan area grafik.
            const SizedBox(height: 16),
            // SizedBox wajib memberi tinggi pasti (190 piksel) karena BarChart butuh batas tinggi saat berada di dalam ListView.
            SizedBox(
              height: 190,
              // Widget utama grafik batang dari package fl_chart.
              child: BarChart(
                // Seluruh pengaturan data, sumbu, garis bantu, dan tooltip grafik dibungkus di BarChartData.
                BarChartData(
                  // Batas tertinggi sumbu Y sesuai perhitungan di atas.
                  maxY: maxY,
                  // Menyebar kedua batang agar jaraknya seimbang di kiri, tengah, dan kanan.
                  alignment: BarChartAlignment.spaceAround,
                  // Pengaturan garis bantu grid di belakang batang.
                  gridData: FlGridData(
                    // Tampilkan garis bantu mendatar agar mudah memperkirakan tinggi nominal.
                    show: true,
                    // Sembunyikan garis tegak (vertikal) supaya tampilan grafik lebih bersih.
                    drawVerticalLine: false,
                    // Bagi tinggi grafik menjadi 4 jarak garis mendatar yang sama rata (maxY / 4).
                    horizontalInterval: maxY / 4,
                  ),
                  // Sembunyikan garis bingkai kotak di sekeliling area grafik.
                  borderData: FlBorderData(show: false),
                  // Pengaturan interaksi sentuhan pada batang grafik.
                  barTouchData: BarTouchData(
                    // Mengatur tampilan balon info (tooltip) yang muncul saat user menyentuh/menekan salah satu batang.
                    touchTooltipData: BarTouchTooltipData(
                      // Membangun isi teks balon berdasarkan batang mana yang disentuh (group = posisi X, rod = batang Y).
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        // Batang posisi x == 0 adalah Pemasukan, selain itu (x == 1) adalah Pengeluaran.
                        final label =
                            group.x == 0 ? 'Pemasukan' : 'Pengeluaran';
                        // Gabungkan label + baris baru (\n) + nominal Rupiah lengkap dari nilai tinggi batang (rod.toY).
                        return BarTooltipItem(
                          '$label\n${AppFormatters.rupiah(rod.toY)}',
                          // Gaya teks putih tebal agar terbaca jelas di atas balon gelap tooltip.
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  // Mengatur label tulisan di keempat sisi grafik (atas, kanan, kiri, bawah).
                  titlesData: FlTitlesData(
                    // Sembunyikan label di sisi atas grafik.
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    // Sembunyikan label di sisi kanan grafik.
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    // Sisi kiri (sumbu Y): tampilkan angka ringkas seperti "25rb", "50rb", "1.0jt".
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        // Aktifkan label sisi kiri.
                        showTitles: true,
                        // Cadangkan lebar 48 piksel agar teks nominal seperti "1.5jt" tidak terpotong.
                        reservedSize: 48,
                        // Dipanggil fl_chart untuk menggambar tiap label angka pada sumbu Y.
                        getTitlesWidget: (value, meta) {
                          // Sembunyikan label angka tepat di puncak (maxY) supaya tidak bertumpuk/kepotong di atas.
                          if (value == maxY) return const SizedBox.shrink();
                          // SideTitleWidget menempatkan label rapi sejajar garis bantu sesuai metadata posisi 'meta'.
                          return SideTitleWidget(
                            meta: meta,
                            // Gunakan rupiahRingkas() agar angka besar tetap muat ringkas di sisi kiri grafik.
                            child: CustomText(
                              AppFormatters.rupiahRingkas(value),
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ),
                    // Sisi bawah (sumbu X): tampilkan nama batang ("Pemasukan" dan "Pengeluaran").
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        // Aktifkan label di bawah batang.
                        showTitles: true,
                        // Cadangkan ruang tinggi 32 piksel untuk teks nama batang.
                        reservedSize: 32,
                        // Dipanggil fl_chart untuk masing-masing posisi X (0 dan 1).
                        getTitlesWidget: (value, meta) {
                          // Jika x == 0 tulis 'Pemasukan', jika x == 1 tulis 'Pengeluaran'.
                          final label =
                              value.toInt() == 0 ? 'Pemasukan' : 'Pengeluaran';
                          return SideTitleWidget(
                            meta: meta,
                            child: CustomText(
                              label,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  // Daftar data batang yang digambar: tepat 2 grup (x=0 Pemasukan, x=1 Pengeluaran).
                  barGroups: [
                    // Grup batang pertama (kiri): Pemasukan.
                    BarChartGroupData(
                      // Posisi horizontal ke-0.
                      x: 0,
                      barRods: [
                        // Konfigurasi tampilan tiang batang Pemasukan.
                        BarChartRodData(
                          // Tinggi batang sesuai total uang masuk.
                          toY: income,
                          // Warna batang hijau pemasukan.
                          color: AppTheme.income,
                          // Lebar batang 36 piksel agar gagah & mudah disentuh untuk tooltip.
                          width: 36,
                          // Bulatkan kedua sudut atas batang (radius 8) supaya lebih modern.
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                      ],
                    ),
                    // Grup batang kedua (kanan): Pengeluaran.
                    BarChartGroupData(
                      // Posisi horizontal ke-1.
                      x: 1,
                      barRods: [
                        // Konfigurasi tampilan tiang batang Pengeluaran.
                        BarChartRodData(
                          // Tinggi batang sesuai total uang keluar.
                          toY: expense,
                          // Warna batang merah pengeluaran.
                          color: AppTheme.expense,
                          // Lebar batang sama (36 piksel) agar seimbang dengan batang Pemasukan.
                          width: 36,
                          // Bulatkan kedua sudut atas batang (radius 8).
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
