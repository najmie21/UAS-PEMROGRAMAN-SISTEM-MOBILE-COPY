// ============================================================================
// KONSEP DASAR — KENAPA ADA STATE LOKAL DI VIEW (StatefulWidget)?
//   - Data transaksi utama tetap dipegang oleh TransactionController (GetX), sedangkan pilihan filter
//     tampilan sementara (bulan terpilih & chip Semua/Pengeluaran/Pemasukan) cukup disimpan di StatefulWidget ini
//     memakai setState() karena hanya berpengaruh pada tampilan halaman Riwayat saja.
//
// RINGKASAN FILE: lib/views/transaction_history_view.dart
// Peran: Halaman Tab Riwayat (tab ke-2 di HomeView) menampilkan SEMUA transaksi + filter bulan & jenis transaksi.
// Terhubung dengan:
//   - home_view.dart (Tab 1 & dibuka juga lewat tombol "Lihat Semua")
//   - transaction_controller.dart (sumber seluruh transaksi & pull-to-refresh)
//   - transaction_card.dart, state_widgets.dart, custom_text.dart, formatters.dart, app_routes.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Halaman ini menampilkan semua riwayat transaksi dari TransactionController
//    dengan filter bulan (Semua Bulan / pilih bulan) dan filter jenis (Semua,
//    Pengeluaran, Pemasukan), plus kotak ringkasan total sesuai hasil filter."
// ============================================================================

// Ambil alat tampilan Flutter (StatefulWidget, Scaffold, ChoiceChip, RefreshIndicator, ListView.builder).
import 'package:flutter/material.dart';
// Ambil GetX untuk Get.find(), Obx, dan Get.toNamed().
import 'package:get/get.dart';
// Ambil intl untuk memformat nama bulan filter ke bahasa Indonesia ("Desember 2026").
import 'package:intl/intl.dart';
// Ambil TransactionController untuk daftar transaksi & pull-to-refresh.
import '../controllers/transaction_controller.dart';
// Ambil konstanta rute (AppRoutes.transactionForm).
import '../routes/app_routes.dart';
// Ambil warna tema aplikasi.
import '../utils/app_theme.dart';
// Ambil formatter Rupiah.
import '../utils/formatters.dart';
// Ambil widget teks DM Sans.
import 'widgets/custom_text.dart';
// Ambil widget loading, kosong, & error.
import 'widgets/state_widgets.dart';
// Ambil kartu 1 baris transaksi.
import 'widgets/transaction_card.dart';

// Class TransactionHistoryView menyimpan pilihan filter lokal (_type, _byMonth, _month) di dalam State.
class TransactionHistoryView extends StatefulWidget {
  // Constructor konstan; super.key adalah identitas widget di Flutter.
  const TransactionHistoryView({super.key});

  // Menghubungkan widget ini ke class State tempat status filter disimpan.
  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

// State _TransactionHistoryViewState menyaring daftar transaksi dari TransactionController dan merendernya.
class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  // Ambil TransactionController yang sudah hidup di memori (didaftarkan oleh HomeBinding).
  final _txC = Get.find<TransactionController>();
  // Pilihan filter jenis: 'all' (Semua), 'expense' (Pengeluaran), atau 'income' (Pemasukan).
  String _type = 'all';
  // Penanda apakah filter per bulan lagi aktif (false = tampilkan 'Semua Bulan', true = saring bulan _month).
  bool _byMonth = false;
  // Bulan & tahun yang disorot saat filter bulanan menyala (awalannya bulan & tahun saat ini, tanggal diset 1 otomatis).
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  // Dekorasi kotak putih dengan sudut membulat & garis tepi tipis (dipakai ulang oleh bar bulan & kotak ringkasan).
  final _boxDeco = BoxDecoration(
    // Warna latar dalam kotak putih bersih.
    color: Colors.white,
    // Sudut kotak dibulatkan 12 piksel.
    borderRadius: BorderRadius.circular(12),
    // Garis tepi abu-abu kehijauan tipis agar kotak terlihat rapi di atas latar halaman.
    border: Border.all(color: const Color(0xFFE6ECEA)),
  );

  // Helper _rp: memformat angka ke Rupiah lalu menghapus spasi di antara "Rp" dan angka (misal "Rp50.000") biar ringkas.
  // RegExp(r'\s+') artinya "semua karakter spasi", diganti menjadi string kosong ''.
  String _rp(double v) => AppFormatters.rupiah(v).replaceAll(RegExp(r'\s+'), '');

  // Fungsi _changeMonth: dipanggil saat panah kiri (delta = -1) atau kanan (delta = +1) ditekan.
  // setState() langsung menggambar ulang layar dengan bulan yang sudah bergeser & otomatis menyalakan _byMonth.
  void _changeMonth(int delta) => setState(() {
    // Ambil waktu saat ini sebagai patokan jika sebelumnya masih mode 'Semua Bulan'.
    final now = DateTime.now();
    // Jika filter bulan sudah aktif, geser _month sejumlah delta (-1 / +1).
    // Jika masih 'Semua Bulan', mulai dulu dari bulan sekarang agar terasa wajar bagi user.
    _month = _byMonth
        ? DateTime(_month.year, _month.month + delta)
        : DateTime(now.year, now.month);
    // Pastikan filter bulanan langsung aktif begitu user menekan panah kiri/kanan.
    _byMonth = true;
  });

  // Method build: menyusun AppBar, bar filter bulan, chip filter jenis, ringkasan total, & daftar transaksi.
  @override
  Widget build(BuildContext context) {
    // Scaffold membentuk kerangka halaman dengan AppBar di atas dan isi halaman di body.
    return Scaffold(
      // Header atas halaman Riwayat Transaksi.
      appBar: AppBar(
        title: const CustomText('Riwayat Transaksi', fontSize: 20, fontWeight: FontWeight.w600),
      ),
      // Obx terus memantau variabel .obs di _txC; tiap ada transaksi ditambah/diubah/dihapus, seluruh body ikut update otomatis.
      body: Obx(() {
        // Jika sedang loading pertama kali dan daftar masih kosong, tampilkan widget loading di tengah layar.
        if (_txC.isLoading.value && _txC.transactions.isEmpty) {
          return const LoadingStateWidget(message: 'Memuat riwayat...');
        }
        // Jika terjadi error dan belum ada data lokal untuk ditampilkan, tampilkan pesan error + tombol Coba Lagi.
        if (_txC.errorMessage.isNotEmpty && _txC.transactions.isEmpty) {
          return ErrorStateWidget(message: _txC.errorMessage.value, onRetry: _txC.loadTransactions);
        }

        // .where(...) menyaring satu per satu transaksi (tx); hanya yang 'return true' yang masuk ke 'list'.
        final list = _txC.transactions.where((tx) {
          // Jika filter jenis bukan 'all' dan jenis transaksi tidak sama dengan _type, buang dari hasil (return false).
          if (_type != 'all' && tx.type != _type) return false;
          // Jika filter bulan aktif dan tahun/bulan transaksi berbeda dari _month, buang dari hasil (return false).
          if (_byMonth && (tx.date.year != _month.year || tx.date.month != _month.month)) return false;
          // Kalau lolos kedua syarat di atas, simpan transaksi ini di daftar hasil filter.
          return true;
        }).toList(); // .toList() mengubah hasil saringan menjadi List siap pakai.

        // Hitung total pemasukan dari hasil filter saja: ambil yg 'income' -> jumlahkan mulai dari 0.0 memakai .fold().
        // Di dalam fold, 's' adalah jumlah sementara (accumulator) dan 't' adalah 1 transaksi yang sedang dihitung.
        final income = list.where((t) => t.type == 'income').fold(0.0, (s, t) => s + t.amount);
        // Hitung total pengeluaran dari hasil filter saja dengan cara yang sama seperti di atas.
        final expense = list.where((t) => t.type == 'expense').fold(0.0, (s, t) => s + t.amount);
        // Jika filter bulan aktif, tampilkan nama bulan penuh Indonesia (misal "Desember 2026"); jika tidak, "Semua Bulan".
        final monthLabel = _byMonth ? DateFormat('MMMM yyyy', 'id_ID').format(_month) : 'Semua Bulan';

        // Column menyusun bagian atas (filter & ringkasan) di atas dan daftar transaksi (Expanded) di bawahnya.
        return Column(
          children: [
            // BAGIAN ATAS: pemilih bulan + 3 tombol chip pilihan jenis transaksi.
            Padding(
              // Jarak luar: kiri 16, atas 14, kanan 16, bawah 8 piksel.
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                // Ratakan anak-anaknya ke tepi kiri.
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kotak pemilih bulan (< Semua Bulan / Desember 2026 [X] >).
                  Container(
                    // Pakai gaya kotak putih tipis yang sudah dibuat di _boxDeco.
                    decoration: _boxDeco,
                    // Row menyusun panah kiri, teks bulan, tombol X (opsional), dan panah kanan secara mendatar.
                    child: Row(
                      children: [
                        // Tombol panah kiri: geser mundur 1 bulan (-1).
                        IconButton(onPressed: () => _changeMonth(-1), icon: const Icon(Icons.chevron_left)),
                        // Expanded membuat area teks bulan mengisi seluruh ruang kosong di tengah bar.
                        Expanded(
                          // InkWell membuat area teks bulan bisa diketuk dengan efek riak air (ripple).
                          child: InkWell(
                            // Ketuk teks bulan untuk menyala/mematikan filter bulanan (toggle true <-> false).
                            onTap: () => setState(() => _byMonth = !_byMonth),
                            child: Padding(
                              // Beri ruang atas-bawah 10 piksel supaya area ketuk nyaman disentuh jari.
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              // Tampilkan label bulan rata tengah; maxLines: 1 + ellipsis agar tidak turun baris jika layar sempit.
                              child: CustomText(monthLabel, fontWeight: FontWeight.w600, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ),
                        // Tombol silang (X) HANYA muncul saat filter bulan sedang aktif untuk langsung reset ke "Semua Bulan".
                        if (_byMonth)
                          IconButton(onPressed: () => setState(() => _byMonth = false), icon: const Icon(Icons.close, size: 18, color: Colors.grey)),
                        // Tombol panah kanan: geser maju 1 bulan (+1).
                        IconButton(onPressed: () => _changeMonth(1), icon: const Icon(Icons.chevron_right)),
                      ],
                    ),
                  ),
                  // Jarak vertikal 8 piksel antara bar bulan dan deretan chip filter jenis.
                  const SizedBox(height: 8),
                  // SingleChildScrollView arah mendatar (horizontal) agar 3 chip bisa digeser ke samping di layar kecil.
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Chip 1: tampilkan semua transaksi (warna hijau tema saat aktif).
                        _chip('all', 'Semua', AppTheme.primary),
                        // Jarak 8 piksel antar chip.
                        const SizedBox(width: 8),
                        // Chip 2: hanya tampilkan pengeluaran (warna merah saat aktif).
                        _chip('expense', 'Pengeluaran', AppTheme.expense),
                        // Jarak 8 piksel antar chip.
                        const SizedBox(width: 8),
                        // Chip 3: hanya tampilkan pemasukan (warna hijau pemasukan saat aktif).
                        _chip('income', 'Pemasukan', AppTheme.income),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // KOTAK RINGKASAN TOTAL: hanya ditampilkan kalau hasil filter tidak kosong (list.isNotEmpty).
            if (list.isNotEmpty)
              Container(
                // Jarak luar kiri 16, kanan 16, bawah 10 piksel.
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                // Jarak ruang dalam kotak kiri-kanan 14, atas-bawah 10 piksel.
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                // Pakai gaya kotak putih tipis _boxDeco.
                decoration: _boxDeco,
                // Jika filter = 'all', tampilkan 2 kolom (Pemasukan | Pengeluaran).
                // Jika filter cuma 1 jenis, tampilkan jumlah transaksi di kiri & total nominalnya di kanan.
                child: _type == 'all'
                    ? Row(
                        children: [
                          // Kolom kiri: total pemasukan hasil filter dengan tanda '+'.
                          _stat('Pemasukan', '+${_rp(income)}', AppTheme.income),
                          // Garis tipis vertikal setinggi 28 piksel sebagai pemisah tengah kedua kolom.
                          Container(width: 1, height: 28, margin: const EdgeInsets.symmetric(horizontal: 12), color: const Color(0xFFE6ECEA)),
                          // Kolom kanan: total pengeluaran hasil filter dengan tanda '-'.
                          _stat('Pengeluaran', '-${_rp(expense)}', AppTheme.expense),
                        ],
                      )
                    : Row(
                        // Pisahkan jumlah transaksi ke ujung kiri dan total nominal ke ujung kanan.
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Menampilkan berapa banyak transaksi yang cocok dengan filter ini.
                          CustomText('${list.length} transaksi', fontSize: 12.5, color: Colors.grey.shade700),
                          // Menampilkan total nominal sesuai jenis terpilih (hijau '+' untuk pemasukan, merah '-' untuk pengeluaran).
                          CustomText(
                            _type == 'income' ? '+${_rp(income)}' : '-${_rp(expense)}',
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: _type == 'income' ? AppTheme.income : AppTheme.expense,
                          ),
                        ],
                      ),
              ),
            // Expanded wajib dipakai di dalam Column agar daftar transaksi mengambil seluruh sisa tinggi layar.
            Expanded(
              // RefreshIndicator membuat daftar bisa ditarik ke bawah (pull-to-refresh) untuk sinkron ulang ke Firestore.
              child: RefreshIndicator(
                // Fungsi sinkronisasi yang dijalankan saat layar ditarik ke bawah.
                onRefresh: _txC.loadTransactions,
                // Jika hasil filter kosong tampilkan EmptyStateWidget; jika ada isinya tampilkan ListView.builder.
                child: list.isEmpty
                    // Tetap dibungkus ListView supaya user tetap bisa tarik-bawah untuk refresh walau datanya kosong.
                    ? ListView(
                        // AlwaysScrollableScrollPhysics memaksa halaman tetap bisa di-scroll/tarik walau isinya sedikit.
                        physics: const AlwaysScrollableScrollPhysics(),
                        // Beri ruang atas 76 piksel agar pesan kosong tampak pas di tengah area.
                        padding: const EdgeInsets.fromLTRB(16, 76, 16, 16),
                        children: [
                          // Pesan kosong berbeda: kalau memang belum punya data vs tidak ada yang cocok dengan filter saat ini.
                          EmptyStateWidget(
                            message: _txC.transactions.isEmpty
                                ? 'Belum ada catatan transaksi.\nMulai catat dari tab Beranda.'
                                : 'Tidak ada transaksi untuk filter ini.',
                          ),
                        ],
                      )
                    // ListView.builder jauh lebih hemat RAM daripada ListView biasa karena hanya menggambar kartu yang kelihatan di layar.
                    : ListView.builder(
                        // Tetap izinkan tarik-bawah untuk refresh walau transaksi cuma 1–2 baris.
                        physics: const AlwaysScrollableScrollPhysics(),
                        // Ruang tepi kiri/kanan 16, atas 4, bawah 24 piksel agar kartu paling bawah tidak mepet navbar.
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        // Total jumlah kartu yang akan dibuat sama dengan panjang hasil filter.
                        itemCount: list.length,
                        // Dipanggil Flutter per baris indeks 'i'; garis bawah '_' menggantikan BuildContext karena tidak dipakai.
                        itemBuilder: (_, i) => TransactionCard(
                          // Kirim data transaksi ke-i ke kartu transaksi.
                          tx: list[i],
                          // Saat kartu diketuk, buka TransactionFormView sambil mengirim list[i] lewat 'arguments' (masuk mode Edit/Hapus).
                          onTap: () => Get.toNamed(AppRoutes.transactionForm, arguments: list[i]),
                        ),
                      ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Helper _chip: membangun 1 tombol ChoiceChip filter jenis transaksi (berubah warna saat dipilih).
  Widget _chip(String val, String label, Color color) {
    // True jika nilai chip ini sama dengan pilihan filter aktif (_type).
    final active = _type == val;
    return ChoiceChip(
      // Teks di dalam chip: warna putih saat aktif (latar berwarna), abu-abu gelap saat tidak aktif (latar putih).
      label: CustomText(label, fontSize: 12.5, fontWeight: FontWeight.w600, color: active ? Colors.white : Colors.grey.shade700),
      // Menentukan apakah chip ini sedang dalam kondisi terpilih.
      selected: active,
      // Sembunyikan tanda centang kecil bawaan ChoiceChip agar tampilannya lebih bersih.
      showCheckmark: false,
      // Membuat ukuran chip sedikit lebih ringkas/pendek.
      visualDensity: VisualDensity.compact,
      // Warna latar chip saat dipilih (hijau tema / merah / hijau pemasukan).
      selectedColor: color,
      // Warna latar chip saat tidak dipilih.
      backgroundColor: Colors.white,
      // Garis tepi chip mengikuti warnanya saat aktif, abu-abu tipis saat tidak aktif.
      side: BorderSide(color: active ? color : const Color(0xFFD6DFDC)),
      // StadiumBorder membuat kedua ujung chip berbentuk kapsul setengah lingkaran penuh.
      shape: const StadiumBorder(),
      // Saat chip diklik, ubah _type jadi 'val' chip ini lalu gambar ulang daftar & ringkasan via setState().
      onSelected: (_) => setState(() => _type = val),
    );
  }

  // Helper _stat: membangun 1 kolom ringkasan kecil (label kecil di atas + angka nominal tebal di bawah).
  // Dibungkus Expanded agar 2 kolom (Pemasukan & Pengeluaran) membagi lebar kotak sama rata 50%-50%.
  Widget _stat(String label, String value, Color color) => Expanded(
    child: Column(
      // Ratakan teks label dan nominal ke kiri.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label kecil ("Pemasukan" atau "Pengeluaran").
        CustomText(label, fontSize: 11, color: Colors.grey.shade600),
        // Angka total Rupiah berwarna; ellipsis (...) mencegah teks luber di layar HP kecil.
        CustomText(value, fontSize: 13.5, fontWeight: FontWeight.bold, color: color, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}
