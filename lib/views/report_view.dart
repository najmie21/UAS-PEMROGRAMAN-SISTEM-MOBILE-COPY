// ============================================================================
// KONSEP DASAR — APA ITU GetView<ReportController> & PIE CHART?
//   - GetView<ReportController> adalah jalan pintas dari GetX supaya halaman ini langsung punya
//     properti 'controller' yang mengarah ke ReportController tanpa perlu menulis Get.find() manual.
//   - Pie Chart (grafik lingkaran) membagi 100% total bulanan menjadi irisan warna per kategori
//     supaya user langsung tahu pos pengeluaran atau sumber pemasukan terbesarnya di bulan tersebut.
//
// RINGKASAN FILE: lib/views/report_view.dart
// Peran: Halaman Tab Laporan Bulanan (tab ke-3 di HomeView) berisi pemilih bulan, 2 PieChart, & tombol Ekspor CSV.
// Terhubung dengan:
//   - home_view.dart & app_pages.dart (Tab Laporan / rute AppRoutes.report)
//   - report_controller.dart (data expenseByCategory, incomeByCategory, monthLabel, changeMonth, exportCsv)
//   - formatters.dart, state_widgets.dart, custom_text.dart, dan package fl_chart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Halaman Laporan mengambil data dari ReportController lalu menggambar 2 grafik
//    lingkaran (Pengeluaran & Pemasukan per kategori) lengkap dengan persentase, ikon,
//    pemilih bulan, dan tombol Ekspor CSV di AppBar."
// ============================================================================

// Ambil komponen PieChart dari package fl_chart.
import 'package:fl_chart/fl_chart.dart';
// Ambil alat tampilan Flutter (Scaffold, ListView, Card, Wrap, ListTile, CircleAvatar).
import 'package:flutter/material.dart';
// Ambil GetX untuk GetView<ReportController> dan Obx.
import 'package:get/get.dart';
// Ambil ReportController sebagai penyedia data laporan bulanan.
import '../controllers/report_controller.dart';
// Ambil formatter Rupiah, ikon kategori, & warna kategori.
import '../utils/formatters.dart';
// Ambil widget teks DM Sans.
import 'widgets/custom_text.dart';
// Ambil EmptyStateWidget untuk tampilan saat bulan tersebut belum ada data.
import 'widgets/state_widgets.dart';

// Class ReportView memakai GetView<ReportController> agar kita bisa langsung menulis 'controller' (pengganti Get.find<ReportController>()).
class ReportView extends GetView<ReportController> {
  // Constructor konstan; super.key adalah identitas widget di Flutter.
  const ReportView({super.key});

  // Method build: menyusun AppBar dengan tombol Ekspor CSV, pemilih bulan, & 2 kartu PieChart.
  @override
  Widget build(BuildContext context) {
    // Scaffold menyediakan kerangka halaman standar (AppBar di atas + isi di body).
    return Scaffold(
      // Header atas halaman Laporan Bulanan.
      appBar: AppBar(
        title: const CustomText(
          'Laporan Bulanan',
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        // Tombol aksi di sisi kanan AppBar.
        actions: [
          // Tombol ikon Download untuk mengekspor transaksi bulan yang sedang dilihat menjadi file .csv lalu dibagikan.
          IconButton(
            icon: const Icon(Icons.download),
            // Keterangan bantuan saat tombol ditekan lama.
            tooltip: 'Ekspor CSV',
            // Langsung arahkan ke fungsi exportCsv() di ReportController (tanpa kurung '()' karena dikirim sebagai callback).
            onPressed: controller.exportCsv,
          ),
        ],
      ),
      // Obx memantau bulan terpilih & daftar transaksi; begitu salah satu berubah, kedua grafik langsung tergambar ulang.
      body: Obx(() {
        // Ubah Map<String, double> (namaKategori -> totalRupiah) menjadi List of MapEntry agar mudah di-looping oleh PieChart & legenda.
        final expenseEntries = controller.expenseByCategory.entries.toList();
        // Sama untuk data pemasukan per kategori di bulan yang sedang dipilih.
        final incomeEntries = controller.incomeByCategory.entries.toList();

        // ListView agar halaman dengan 2 kartu grafik lingkaran bisa di-scroll mulus di semua ukuran layar HP.
        return ListView(
          // Jarak ruang dalam 16 piksel di seluruh sisi tepi layar.
          padding: const EdgeInsets.all(16),
          children: [
            // Baris navigasi bulan: panah kiri (bulan lalu), teks nama bulan di tengah, panah kanan (bulan depan).
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Geser bulan mundur 1 (-1).
                IconButton(
                  onPressed: () => controller.changeMonth(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                // Expanded agar nama bulan selalu berada tepat di tengah di antara kedua tombol panah.
                Expanded(
                  child: CustomText(
                    // Teks bulan bahasa Indonesia dari ReportController (misal "Desember 2026").
                    controller.monthLabel,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.center,
                    // Cegah teks bulan pecah jadi 2 baris di layar sempit.
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Geser bulan maju 1 (+1).
                IconButton(
                  onPressed: () => controller.changeMonth(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            // Jarak vertikal 8 piksel sebelum kartu grafik pertama.
            const SizedBox(height: 8),
            // Kartu Grafik Lingkaran 1: Pengeluaran per Kategori (dibuat lewat helper _buildPieSection biar tidak copy-paste kode).
            _buildPieSection(
              title: 'Pengeluaran per Kategori',
              emptyMessage: 'Belum ada pengeluaran di bulan ini.',
              entries: expenseEntries,
            ),
            // Jarak vertikal 16 piksel di antara kedua kartu grafik lingkaran.
            const SizedBox(height: 16),
            // Kartu Grafik Lingkaran 2: Pemasukan per Kategori.
            _buildPieSection(
              title: 'Pemasukan per Kategori',
              emptyMessage: 'Belum ada pemasukan di bulan ini.',
              entries: incomeEntries,
            ),
          ],
        );
      }),
    );
  }

  // Helper _buildPieSection: dipanggil 2 kali (sekali untuk Pengeluaran, sekali untuk Pemasukan) untuk menggambar 1 kartu donat + legendanya.
  // Parameter 'entries' berisi pasangan (key = nama kategori, value = total nominal kategori tersebut).
  Widget _buildPieSection({
    required String title,
    required String emptyMessage,
    required List<MapEntry<String, double>> entries,
  }) {
    // Hitung total keseluruhan nominal di kartu ini memakai .fold() (mulai dari 0, lalu tambahkan tiap e.value).
    // Dipakai untuk menampilkan total di judul kartu sekaligus menghitung persentase (%) tiap irisan donat.
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    // Card membungkus grafik dan rinciannya di dalam 1 kotak putih bersudut membulat.
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        // Ruang dalam 16 piksel di sekeliling isi kartu.
        padding: const EdgeInsets.all(16),
        child: Column(
          // Ratakan judul & isi ke sisi kiri.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SizedBox Selebar penuh agar Wrap bisa mendorong teks total ke tepi kanan kartu.
            SizedBox(
              width: double.infinity,
              // Wrap berbeda dari Row: kalau judul + angka total terlalu panjang di layar sempit, angkanya otomatis turun ke baris bawah (anti-overflow).
              child: Wrap(
                // Jarakkan judul di kiri & total di kanan.
                alignment: WrapAlignment.spaceBetween,
                // Sejajarkan posisi vertikal kedua teks di tengah.
                crossAxisAlignment: WrapCrossAlignment.center,
                // Jarak mendatar antar elemen jika satu baris.
                spacing: 8,
                // Jarak vertikal antar baris jika terpaksa turun baris.
                runSpacing: 4,
                children: [
                  // Judul kartu ("Pengeluaran per Kategori" / "Pemasukan per Kategori").
                  CustomText(
                    title,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  // Tampilkan total Rupiah hanya jika nilainya lebih dari 0.
                  if (total > 0)
                    CustomText(
                      AppFormatters.rupiah(total),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                ],
              ),
            ),
            // Jarak vertikal 12 piksel antara header kartu dan area grafik.
            const SizedBox(height: 12),
            // Jika di bulan ini tidak ada transaksi kategori tersebut, tampilkan EmptyStateWidget.
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: EmptyStateWidget(message: emptyMessage),
              )
            // 'else ...[...]' adalah spread operator untuk memasukkan beberapa widget sekaligus (PieChart + spasi + legenda) ke Column.
            else ...[
              // Beri tinggi pasti 200 piksel karena PieChart butuh batas tinggi yang jelas di dalam ListView.
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    // Celah putih tipis sebesar 2 piksel antar irisan kategori supaya batasnya tegas.
                    sectionsSpace: 2,      // Celah tipis antar irisan warna
                    // Lubang lingkaran kosong di tengah berjari-jari 36 piksel sehingga grafik berbentuk donat.
                    centerSpaceRadius: 36, // Lubang tengah gaya donat
                    // Ubah setiap data kategori (entry) menjadi 1 irisan warna (PieChartSectionData).
                    sections: entries.map((entry) {
                      // Hitung persentase: (nominal kategori / total keseluruhan) * 100, lalu bulatkan tanpa koma (.toStringAsFixed(0)).
                      // Dicek 'total > 0' dulu supaya tidak terjadi pembagian dengan nol.
                      final percent = total > 0
                          ? (entry.value / total * 100).toStringAsFixed(0)
                          : '0';
                      return PieChartSectionData(
                        // Besar sudut irisan dihitung otomatis oleh fl_chart dari nilai Rupiah ini.
                        value: entry.value,
                        // Teks label yang tertulis di tengah irisan (contoh: "45%").
                        title: '$percent%',
                        // Warna irisan diambil dari AppFormatters supaya selalu sama dengan warna ikon di kartu & form.
                        color: AppFormatters.categoryColor(entry.key),
                        // Ketebalan/jari-jari cincin irisan donat.
                        radius: 60,
                        // Gaya tulisan persentase putih tebal agar jelas di atas warna irisan.
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList(), // .toList() mengubah hasil map menjadi List<PieChartSectionData>.
                  ),
                ),
              ),
              // Jarak vertikal 8 piksel antara grafik donat dan daftar legenda di bawahnya.
              const SizedBox(height: 8),
              // Buat 1 baris legenda (ListTile) untuk tiap kategori di bawah grafik.
              // '...' membongkar List<ListTile> agar langsung menjadi anak Column.
              ...entries.map((entry) {
                // Ambil warna khas kategori ini sekali saja biar dipakai ulang di lingkaran latar & warna ikon.
                final color = AppFormatters.categoryColor(entry.key);
                return ListTile(
                  // dense: true membuat tinggi baris lebih rapat/ringkas agar daftar legenda tidak memakan terlalu banyak tempat.
                  dense: true,
                  // Hilangkan padding kiri-kanan bawaan agar rata lurus dengan judul kartu di atas.
                  contentPadding: EdgeInsets.zero,
                  // Ikon kategori di dalam lingkaran warna transparan lembut (alpha 0.15 = transparansi 15%).
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(
                      AppFormatters.categoryIcon(entry.key),
                      size: 18,
                      color: color,
                    ),
                  ),
                  // Nama kategori (entry.key) di tengah baris.
                  title: CustomText(
                    entry.key,
                    fontSize: 13,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Total Rupiah kategori (entry.value) di ujung kanan baris.
                  trailing: CustomText(
                    AppFormatters.rupiah(entry.value),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
