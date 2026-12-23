// ============================================================================
// KONSEP DASAR — APA ITU BOTTOM NAVIGATION BAR & INDEXED STACK?
//   - BottomNavigationBar adalah menu 4 tab di bagian bawah layar (Beranda, Riwayat, Laporan, Profil).
//   - IndexedStack dipakai untuk menumpuk ke-4 halaman tab tersebut dan hanya menampilkan 1 tab aktif
//     sesuai _currentIndex — kelebihannya, isi/filter di tab lain tidak kereset saat kita pindah-pindah tab.
//
// RINGKASAN FILE: lib/views/home_view.dart
// Peran: Wadah utama setelah login berisi BottomNavigationBar 4 tab dan tampilan isi tab Beranda.
// Terhubung dengan:
//   - app_pages.dart & home_binding.dart (rute AppRoutes.home)
//   - transaction_controller.dart (data saldo, grafik, dan 5 transaksi terbaru)
//   - transaction_history_view.dart, report_view.dart, settings_view.dart (3 tab lainnya)
//   - summary_card.dart, income_expense_bar_chart.dart, transaction_card.dart, state_widgets.dart, custom_text.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "HomeView adalah wadah 4 tab navbar (Beranda, Riwayat, Laporan, Profil) pakai
//    IndexedStack biar isi tab tidak kereset waktu pindah tab. Di tab Beranda tampil
//    kartu saldo, grafik batang, 5 transaksi terbaru, tombol Lihat Semua, & tombol + Catat."
//
// KAMUS SIMBOL DI FILE INI:
//   - 'Obx(() { ... })' : otomatis menggambar ulang Beranda saat saldo/transaksi berubah
//   - '...recentTx.map((tx) => TransactionCard(...))' : ubah 5 data transaksi jadi 5 kartu lalu masukkan ke ListView
// ============================================================================

// Ambil alat tampilan Flutter (StatefulWidget, Scaffold, IndexedStack, BottomNavigationBar, FloatingActionButton).
import 'package:flutter/material.dart';
// Ambil GetX untuk Get.find(), Obx, dan Get.toNamed().
import 'package:get/get.dart';
// Ambil TransactionController untuk data saldo, grafik, & 5 transaksi terbaru.
import '../controllers/transaction_controller.dart';
// Ambil konstanta alamat rute (AppRoutes.transactionForm).
import '../routes/app_routes.dart';
// Ambil warna utama Homely.
import '../utils/app_theme.dart';
// Ambil halaman Tab 2: Laporan.
import 'report_view.dart';
// Ambil halaman Tab 3: Profil & Pengaturan.
import 'settings_view.dart';
// Ambil halaman Tab 1: Riwayat Transaksi lengkap.
import 'transaction_history_view.dart';
// Ambil widget teks DM Sans.
import 'widgets/custom_text.dart';
// Ambil widget grafik batang Pemasukan vs Pengeluaran.
import 'widgets/income_expense_bar_chart.dart';
// Ambil widget tampilan loading, kosong, & error.
import 'widgets/state_widgets.dart';
// Ambil widget kartu hijau ringkasan saldo.
import 'widgets/summary_card.dart';
// Ambil widget kartu 1 baris transaksi.
import 'widgets/transaction_card.dart';

// Class HomeView memakai StatefulWidget untuk menyimpan nomor tab navbar yang sedang aktif (_currentIndex).
class HomeView extends StatefulWidget {
  // Constructor konstan; super.key adalah identitas widget bagi Flutter.
  const HomeView({super.key});

  // Menghubungkan widget ini ke class State tempat nomor tab aktif disimpan.
  @override
  State<HomeView> createState() => _HomeViewState();
}

// State _HomeViewState mengatur perpindahan 4 tab navbar dan menggambar isi tab Beranda.
class _HomeViewState extends State<HomeView> {
  // Penanda tab mana yang sedang dibuka user: 0 = Beranda, 1 = Riwayat, 2 = Laporan, 3 = Profil.
  int _currentIndex = 0;

  // Method build: menyusun Scaffold utama berisi IndexedStack (4 tab) + BottomNavigationBar di bawah layar.
  @override
  Widget build(BuildContext context) {
    // Scaffold menyediakan wadah layar utama dengan body di atas dan navbar di bagian paling bawah.
    return Scaffold(
      // IndexedStack menumpuk 4 halaman tab secara bersamaan di memori dan hanya memperlihatkan tab nomor _currentIndex.
      // Kelebihannya dibanding langsung mengganti body: posisi scroll & filter bulan di tab lain tidak kereset saat pindah tab.
      body: IndexedStack(
        // Nomor urut halaman yang saat ini ditampilkan ke layar (0 sampai 3).
        index: _currentIndex,
        children: [
          // Halaman indeks 0: isi tab Beranda (dibuat lewat fungsi _buildBerandaTab di bawah).
          _buildBerandaTab(),             // Tab 0: Beranda
          // Halaman indeks 1: halaman Riwayat Transaksi lengkap beserta filter.
          const TransactionHistoryView(), // Tab 1: Riwayat
          // Halaman indeks 2: halaman Laporan Bulanan (2 PieChart & ekspor CSV).
          const ReportView(),             // Tab 2: Laporan
          // Halaman indeks 3: halaman Profil, pengingat harian, & Logout.
          const SettingsView(),           // Tab 3: Profil
        ],
      ),
      // Menu navigasi tetap 4 tab di bagian bawah layar HP.
      bottomNavigationBar: BottomNavigationBar(
        // BottomNavigationBarType.fixed wajib dipasang jika tab >= 4 agar semua teks label & warna tetap muncul normal (tidak geser/hilang).
        type: BottomNavigationBarType.fixed,
        // Menentukan tab mana yang diberi sorotan warna aktif.
        currentIndex: _currentIndex,
        // Warna ikon & teks untuk tab yang sedang aktif (hijau utama Homely).
        selectedItemColor: AppTheme.primary,
        // Warna ikon & teks untuk 3 tab lainnya yang tidak aktif.
        unselectedItemColor: Colors.grey,
        // Ukuran teks label tab aktif agar tidak membesar berlebihan.
        selectedFontSize: 12,
        // Ukuran teks label tab tidak aktif disamakan agar rapi.
        unselectedFontSize: 12,
        // Saat user mengetuk salah satu tab, setState() mengubah _currentIndex sehingga IndexedStack langsung menampilkan tab itu.
        onTap: (index) => setState(() => _currentIndex = index),
        // Daftar 4 tombol tab berurutan sesuai indeks anak di IndexedStack di atas.
        items: const [
          // Tab 0: Beranda (ikon rumah garis saat tidak aktif, rumah penuh saat aktif).
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          // Tab 1: Riwayat (ikon struk panjang).
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          // Tab 2: Laporan (ikon diagram lingkaran).
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline),
            activeIcon: Icon(Icons.pie_chart),
            label: 'Laporan',
          ),
          // Tab 3: Profil (ikon orang).
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // Method _buildBerandaTab: membangun tampilan Tab 0 (Beranda) lengkap dengan kartu saldo, grafik batang, 5 transaksi terbaru, & FAB Catat.
  Widget _buildBerandaTab() {
    // Mengambil TransactionController yang sudah didaftarkan secara lazyPut oleh HomeBinding.
    final controller = Get.find<TransactionController>();

    // Tab Beranda punya Scaffold sendiri supaya bisa memiliki AppBar judul "Homely" dan tombol melayang "+ Catat" sendiri.
    return Scaffold(
      // Header atas khusus tab Beranda.
      appBar: AppBar(
        title: const CustomText(
          'Homely',
          // Ukuran huruf judul aplikasi.
          fontSize: 20,
          // Ketebalan SemiBold.
          fontWeight: FontWeight.w600,
        ),
      ),
      // Obx memantau semua variabel .obs di controller; begitu transaksi/saldo berubah, seluruh isi Beranda otomatis ikut update.
      body: Obx(() {
        // Jika sedang memuat awal dari database dan daftar transaksi masih kosong, tampilkan indikator loading di tengah layar.
        if (controller.isLoading.value && controller.transactions.isEmpty) {
          return const LoadingStateWidget(message: 'Mengambil catatan Homely...');
        }
        // Jika terjadi error dan belum ada data lokal sama sekali, tampilkan pesan error beserta tombol Coba Lagi.
        if (controller.errorMessage.isNotEmpty &&
            controller.transactions.isEmpty) {
          return ErrorStateWidget(
            message: controller.errorMessage.value,
            // Saat tombol Coba Lagi ditekan, panggil ulang loadTransactions().
            onRetry: controller.loadTransactions,
          );
        }

        // .take(5) hanya mengambil maksimal 5 transaksi teratas (paling baru) agar halaman Beranda tetap ringkas & tidak terlalu panjang.
        // .toList() mengubah hasil take menjadi List biasa.
        final recentTx = controller.transactions.take(5).toList();

        // RefreshIndicator memungkinkan user menarik layar dari atas ke bawah (pull-to-refresh) untuk sinkronisasi manual ke cloud.
        return RefreshIndicator(
          // Saat ditarik ke bawah, panggil loadTransactions() dan tunggu sampai selesai.
          onRefresh: controller.loadTransactions,
          // ListView menyusun kartu-kartu Beranda secara vertikal dan otomatis bisa di-scroll.
          child: ListView(
            // Jarak ruang dalam 16 piksel di seluruh sisi tepi layar.
            padding: const EdgeInsets.all(16),
            children: [
              // 1. Kartu hijau ringkasan keuangan: menampilkan Sisa Saldo, Total Pemasukan, dan Total Pengeluaran.
              SummaryCard(
                balance: controller.balance,
                income: controller.totalIncome,
                expense: controller.totalExpense,
              ),
              // Jarak vertikal 16 piksel sebelum grafik batang.
              const SizedBox(height: 16),
              // 2. Grafik batang 2 tiang (perbandingan Pemasukan vs Pengeluaran).
              IncomeExpenseBarChart(
                income: controller.totalIncome,
                expense: controller.totalExpense,
              ),
              // Jarak vertikal 20 piksel sebelum judul daftar transaksi terbaru.
              const SizedBox(height: 20),
              // 3. Baris judul "Transaksi Terbaru" di kiri dan tombol teks "Lihat Semua" di kanan.
              Row(
                children: [
                  // Expanded membuat teks judul mengambil sisa lebar sehingga tombol "Lihat Semua" terdorong rapi ke ujung kanan.
                  const Expanded(
                    child: CustomText(
                      'Transaksi Terbaru',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      // Batasi 1 baris dan potong jadi "..." jika layar HP sangat kecil.
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Tombol teks "Lihat Semua": saat diklik langsung berpindah ke Tab Riwayat (indeks 1) tanpa membuka halaman baru.
                  TextButton(
                    onPressed: () => setState(() => _currentIndex = 1),
                    style: TextButton.styleFrom(
                      // Perkecil padding bawaan TextButton agar tinggi baris judul tetap ramping.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      // Hapus ukuran minimum bawaan tombol (default 48px) agar teks pas sejajar dengan judul.
                      minimumSize: Size.zero,
                      // Rapatkan area sentuh tombol mengikuti ukuran teksnya.
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const CustomText(
                      'Lihat Semua',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              // Jarak vertikal 10 piksel ke daftar kartu transaksi.
              const SizedBox(height: 10),
              // Jika belum ada transaksi sama sekali, tampilkan gambar/pesan kosong (EmptyStateWidget).
              if (recentTx.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: EmptyStateWidget(
                    message:
                        'Belum ada catatan.\nTekan tombol + untuk mulai mencatat.',
                  ),
                )
              // Kalau sudah ada transaksi, tampilkan maksimal 5 kartu.
              else
                // Tanda '...' (spread operator) "membongkar" List hasil .map() supaya tiap TransactionCard masuk langsung jadi anak ListView.
                ...recentTx.map(
                  (tx) => TransactionCard(
                    // Kirim data 1 transaksi ini ke kartu.
                    tx: tx,
                    // Saat kartu diketuk, buka halaman form sambil mengirim 'tx' lewat arguments (masuk mode Edit/Hapus).
                    onTap: () =>
                        Get.toNamed(AppRoutes.transactionForm, arguments: tx),
                  ),
                ),
              // Ruang kosong setinggi 88 piksel di bagian paling bawah agar kartu ke-5 tidak tertutup tombol melayang "+ Catat".
              const SizedBox(height: 88),
            ],
          ),
        );
      }),
      // FloatingActionButton.extended adalah tombol melayang berbentuk kapsul panjang dengan ikon '+' dan tulisan "Catat".
      floatingActionButton: FloatingActionButton.extended(
        // Warna latar hijau utama Homely.
        backgroundColor: AppTheme.primary,
        // Warna ikon '+' dan teks "Catat" putih agar kontras.
        foregroundColor: Colors.white,
        // Saat ditekan, buka halaman form TANPA arguments sehingga form masuk ke mode Tambah Transaksi Baru.
        onPressed: () => Get.toNamed(AppRoutes.transactionForm),
        icon: const Icon(Icons.add),
        label: const CustomText(
          'Catat',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
