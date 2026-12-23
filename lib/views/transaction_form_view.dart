// ============================================================================
// KONSEP DASAR — BAGAIMANA 1 FORM BISA UNTUK TAMBAH, EDIT, DAN HAPUS?
//   - Kuncinya ada di Get.arguments: saat tombol '+ Catat' ditekan, halaman ini dibuka TANPA argumen
//     (_editingTx == null -> mode Tambah Baru). Saat kartu transaksi diketuk, data transaksinya dikirim
//     lewat Get.arguments (_editingTx != null -> mode Edit, kolom otomatis terisi & ikon Hapus muncul di AppBar).
//
// RINGKASAN FILE: lib/views/transaction_form_view.dart
// Peran: Halaman formulir serbaguna untuk Tambah Transaksi Baru, Edit Transaksi Lama, & Hapus Transaksi (dengan dialog konfirmasi).
// Terhubung dengan:
//   - home_view.dart & transaction_history_view.dart (dibuka lewat AppRoutes.transactionForm)
//   - transaction_controller.dart (memanggil saveTransaction() & deleteTransaction())
//   - transaction_model.dart, formatters.dart, app_theme.dart, custom_text.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Satu form untuk 3 aksi: kalau dibuka tanpa argumen -> mode Tambah Baru;
//    kalau dibuka dari klik kartu transaksi (membawa Get.arguments) -> mode Edit,
//    kolom otomatis terisi data lama, dan muncul ikon Hapus di pojok kanan atas."
// ============================================================================

// Ambil firebase_auth untuk mengambil kode akun (UID) user yang lagi login saat membentuk transaksi baru.
import 'package:firebase_auth/firebase_auth.dart';
// Ambil alat tampilan Flutter (Form, SegmentedButton, TextFormField, DropdownButtonFormField, showDatePicker).
import 'package:flutter/material.dart';
// Ambil GetX untuk Get.find(), Get.arguments, Get.defaultDialog(), & Get.back().
import 'package:get/get.dart';
// Ambil TransactionController untuk menyimpan & menghapus transaksi.
import '../controllers/transaction_controller.dart';
// Ambil model data transaksi.
import '../models/transaction_model.dart';
// Ambil warna tema (AppTheme.expense untuk tombol hapus).
import '../utils/app_theme.dart';
// Ambil daftar kategori, ikon, warna, & format tanggal.
import '../utils/formatters.dart';
// Ambil widget teks DM Sans.
import 'widgets/custom_text.dart';

// Class TransactionFormView mengelola isi form, pilihan jenis/kategori, dan tanggal terpilih.
// Memakai StatefulWidget karena isi form (jenis, kategori, tanggal) berubah langsung saat user mengetik/memilih.
class TransactionFormView extends StatefulWidget {
  // Constructor konstan; super.key adalah identitas widget untuk Flutter.
  const TransactionFormView({super.key});

  // Menghubungkan widget ini ke class State tempat seluruh logika & data sementara form disimpan.
  @override
  State<TransactionFormView> createState() => _TransactionFormViewState();
}

// State _TransactionFormViewState mendeteksi apakah form dibuka untuk Tambah Baru atau Edit/Hapus.
class _TransactionFormViewState extends State<TransactionFormView> {
  // Penanda/kunci unik milik widget Form agar kita bisa memanggil _formKey.currentState!.validate() untuk mengecek semua kolom sekaligus.
  final _formKey = GlobalKey<FormState>();
  // Mengambil TransactionController yang sudah didaftarkan di HomeBinding agar kita bisa memanggil simpan/hapus.
  final _txController = Get.find<TransactionController>();

  // Controller kotak input teks: menyimpan & membaca apa yang diketik user di kolom Nama Transaksi.
  final _titleC = TextEditingController();
  // Controller kotak input teks untuk kolom Nominal uang.
  final _amountC = TextEditingController();
  // Controller kotak input teks untuk kolom Catatan Tambahan.
  final _noteC = TextEditingController();

  // Menyimpan data transaksi lama jika mode Edit; tanda '?' artinya boleh null (kosong saat mode Tambah Baru).
  TransactionModel? _editingTx;
  // Jenis transaksi terpilih saat ini; nilai bawaannya 'expense' (Pengeluaran).
  String _type = 'expense';
  // Kategori terpilih saat ini; nilai bawaannya item pertama dari daftar kategori pengeluaran ('Belanja Dapur').
  String _category = AppFormatters.expenseCategories.first;
  // Tanggal transaksi terpilih saat ini; nilai bawaannya tanggal & waktu hari ini (DateTime.now()).
  DateTime _selectedDate = DateTime.now();

  // Lifecycle initState: otomatis dijalankan 1 kali tepat saat halaman form pertama kali dibuka.
  // Tugasnya: mengecek apakah halaman ini dibuka membawa data lama (mode Edit) lewat Get.arguments.
  @override
  void initState() {
    // Wajib memanggil initState() milik class induk (State) terlebih dahulu.
    super.initState();
    // 'is TransactionModel' mengecek apakah data kiriman dari halaman sebelumnya benar bertipe TransactionModel.
    if (Get.arguments is TransactionModel) {
      // 'as TransactionModel' menegaskan tipe data kiriman itu lalu menyimpannya ke _editingTx (tanda masuk mode Edit).
      _editingTx = Get.arguments as TransactionModel;
      // Tanda '!' artinya "saya yakin _editingTx tidak null" (karena sudah dicek di baris if di atas).
      // Isi kotak Nama Transaksi dengan judul lama.
      _titleC.text = _editingTx!.title;
      // Ubah nominal double (misal 50000.0) ke bilangan bulat (.toInt()) lalu ke teks (.toString()) agar tampil "50000" tanpa ".0".
      _amountC.text = _editingTx!.amount.toInt().toString();
      // Isi kotak Catatan Tambahan dengan catatan lama (kalau dulu kosong, isinya string kosong '').
      _noteC.text = _editingTx!.note;
      // Set pilihan jenis (Pengeluaran/Pemasukan) sesuai data lama.
      _type = _editingTx!.type;
      // Set pilihan dropdown kategori sesuai data lama.
      _category = _editingTx!.category;
      // Set tanggal transaksi sesuai data lama.
      _selectedDate = _editingTx!.date;
    }
  }

  // Lifecycle dispose: otomatis jalan saat halaman form ditutup.
  // Wajib membersihkan semua TextEditingController agar memori (RAM) HP tidak bocor.
  @override
  void dispose() {
    // Lepaskan memori controller Nama Transaksi.
    _titleC.dispose();
    // Lepaskan memori controller Nominal.
    _amountC.dispose();
    // Lepaskan memori controller Catatan.
    _noteC.dispose();
    // Wajib memanggil dispose() milik class induk di akhir.
    super.dispose();
  }

  // Fungsi _submit: dipanggil saat user menekan tombol "Simpan Catatan" atau "Perbarui Catatan".
  // Memvalidasi seluruh kolom, membentuk objek TransactionModel, lalu mengirimkannya ke TransactionController.
  void _submit() {
    // Jalankan semua validator di dalam Form; kalau ada satu saja yang gagal (return false), hentikan proses simpan.
    if (!_formKey.currentState!.validate()) return;

    // Ambil UID akun yang sedang login; '?.' artinya kalau user null jangan crash, dan '??' memberi cadangan teks kosong ''.
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    // Bungkus seluruh isi kolom form menjadi 1 objek TransactionModel yang siap disimpan ke SQLite & Firestore.
    final tx = TransactionModel(
      // Kalau mode Edit (_editingTx?.id tidak null) pakai ID lama agar menimpa data lama; kalau Tambah Baru buat ID unik dari milidetik waktu sekarang.
      id: _editingTx?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      // Simpan UID pemilik transaksi supaya data antar akun tidak tercampur.
      userId: uid,
      // Ambil teks judul lalu .trim() untuk membuang spasi tak sengaja di awal/akhir kalimat.
      title: _titleC.text.trim(),
      // Ubah teks nominal (misal "50000") menjadi angka double (50000.0) karena sudah dipastikan valid oleh validator.
      amount: double.parse(_amountC.text.trim()),
      // Jenis transaksi terpilih ('expense' atau 'income').
      type: _type,
      // Nama kategori yang dipilih di dropdown.
      category: _category,
      // Objek tanggal yang dipilih lewat date picker (atau hari ini).
      date: _selectedDate,
      // Teks catatan opsional yang juga sudah dibersihkan spasi pinggirnya.
      note: _noteC.text.trim(),
    );

    // Serahkan data transaksi ke TransactionController (disimpan ke SQLite dulu, lalu ke Firestore jika online).
    _txController.saveTransaction(tx);
  }

  // Fungsi _confirmDelete: dipanggil saat ikon tempat sampah di AppBar (khusus mode Edit) diketuk.
  // Menampilkan popup konfirmasi supaya user tidak tidak sengaja menghapus catatannya.
  void _confirmDelete() {
    // Salin _editingTx ke variabel lokal 'tx' agar lebih aman dicek null.
    final tx = _editingTx;
    // Pengaman: kalau entah bagaimana sedang tidak mode Edit (tx null), langsung keluar dari fungsi.
    if (tx == null) return;

    // Tampilkan dialog konfirmasi bawaan GetX tanpa perlu menulis showDialog manual.
    Get.defaultDialog(
      // Judul tebal di bagian atas dialog.
      title: 'Hapus Catatan?',
      // Gaya huruf judul dialog.
      titleStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      // Isi pertanyaan yang menyebut nama transaksi agar user yakin mana yang akan dihapus.
      middleText: 'Yakin ingin menghapus "${tx.title}"?',
      // Teks tombol setuju hapus.
      textConfirm: 'Hapus',
      // Teks tombol batal hapus.
      textCancel: 'Batal',
      // Warna teks putih di atas tombol merah hapus agar kontras terbaca.
      confirmTextColor: Colors.white,
      // Warna tombol hapus memakai warna merah pengeluaran (AppTheme.expense).
      buttonColor: AppTheme.expense,
      // Warna teks tombol batal abu-abu gelap agar tidak lebih mencolok daripada tombol hapus.
      cancelTextColor: Colors.grey.shade700,
      // Aksi yang dijalankan kalau user menekan tombol "Hapus".
      onConfirm: () {
        // Simpan ID transaksi ke variabel lokal sebelum halaman ditutup.
        final txId = tx.id;
        // Get.back() pertama untuk menutup popup dialog konfirmasi.
        Get.back(); // Tutup dialog konfirmasi
        // Get.back() kedua untuk menutup halaman Edit dan kembali ke Beranda / Riwayat.
        Get.back(); // Tutup halaman edit
        // Panggil fungsi hapus di TransactionController (hapus dari SQLite, layar, & Firestore / antrean pending_deletes).
        _txController.deleteTransaction(txId);
      },
    );
  }

  // Method build: menyusun tampilan AppBar (beserta tombol hapus jika mode Edit) dan seluruh isi form.
  @override
  Widget build(BuildContext context) {
    // Operator ternary (kondisi ? jika_benar : jika_salah):
    // kalau jenisnya 'expense', dropdown memakai daftar kategori pengeluaran; kalau bukan, pakai kategori pemasukan.
    final categories = _type == 'expense'
        ? AppFormatters.expenseCategories
        : AppFormatters.incomeCategories;

    // Pengaman: misalnya data lama punya kategori yang tidak ada di daftar terbaru (seperti ejaan lama),
    // otomatis reset ke kategori pertama agar DropdownButtonFormField tidak crash/error.
    if (!categories.contains(_category)) {
      _category = categories.first;
    }

    // Scaffold menyediakan kerangka halaman standar Flutter (AppBar di atas + body di bawah).
    return Scaffold(
      // Bagian header atas halaman.
      appBar: AppBar(
        // Judul berubah otomatis: 'Catat Transaksi' saat mode Tambah Baru, 'Edit Transaksi' saat mode Edit.
        title: CustomText(
          _editingTx == null ? 'Catat Transaksi' : 'Edit Transaksi',
          // Ukuran huruf judul AppBar.
          fontSize: 20,
          // Ketebalan huruf agak tebal (SemiBold).
          fontWeight: FontWeight.w600,
        ),
        // Daftar tombol ikon di sisi kanan AppBar.
        actions: [
          // 'if (_editingTx != null)' artinya ikon tempat sampah HANYA ditampilkan saat mode Edit.
          if (_editingTx != null)
            IconButton(
              // Ikon tempat sampah garis tipis.
              icon: const Icon(Icons.delete_outline),
              // Teks bantuan saat ikon ditekan lama (long press).
              tooltip: 'Hapus Catatan',
              // Saat diketuk, tampilkan popup konfirmasi hapus.
              onPressed: _confirmDelete,
            ),
        ],
      ),
      // Widget Form membungkus semua kolom input agar bisa divalidasi serentak lewat _formKey.
      body: Form(
        // Hubungkan widget Form ini ke _formKey yang dideklarasikan di atas.
        key: _formKey,
        // Memakai ListView agar isi form otomatis bisa di-scroll saat keyboard HP muncul (anti-overflow).
        child: ListView(
          // Jarak ruang kosong 16 piksel di seluruh sisi dalam form.
          padding: const EdgeInsets.all(16),
          children: [
            // Tombol pilih jenis transaksi (Pengeluaran / Pemasukan) berbentuk tombol ganda tersegmen.
            SegmentedButton<String>(
              // Daftar dua pilihan tombol yang bisa diklik user.
              segments: const [
                // Pilihan pertama: nilai internal 'expense' untuk Pengeluaran.
                ButtonSegment(
                  // Nilai yang akan masuk ke variabel _type saat tombol ini dipilih.
                  value: 'expense',
                  // Teks label yang dilihat user.
                  label: CustomText('Pengeluaran', fontWeight: FontWeight.w500),
                  // Ikon keranjang belanja di sebelah kiri teks.
                  icon: Icon(Icons.shopping_cart),
                ),
                // Pilihan kedua: nilai internal 'income' untuk Pemasukan.
                ButtonSegment(
                  // Nilai yang akan masuk ke variabel _type saat tombol ini dipilih.
                  value: 'income',
                  // Teks label yang dilihat user.
                  label: CustomText('Pemasukan', fontWeight: FontWeight.w500),
                  // Ikon dompet di sebelah kiri teks.
                  icon: Icon(Icons.wallet),
                ),
              ],
              // Kurung kurawal {_type} membuat sebuah Set (syarat wajib SegmentedButton untuk menandai tombol mana yang aktif).
              selected: {_type},
              // Jalan setiap kali user menekan tombol Pengeluaran atau Pemasukan.
              // setState() memberi tahu Flutter agar tampilan form langsung digambar ulang dengan pilihan baru.
              onSelectionChanged: (val) => setState(() {
                // val adalah Set berisi nilai tombol yang baru diklik; val.first mengambil nilainya ('expense'/'income').
                _type = val.first;
                // Begitu jenis berubah, reset pilihan kategori ke item pertama dari daftar kategori jenis yang baru
                // supaya kategori pengeluaran (misal Belanja Dapur) tidak nyangkut di transaksi pemasukan.
                _category = (_type == 'expense'
                        ? AppFormatters.expenseCategories
                        : AppFormatters.incomeCategories)
                    .first;
              }),
            ),
            // Jarak vertikal kosong setinggi 16 piksel antar kolom input.
            const SizedBox(height: 16),
            // Kolom input Nama / Judul Transaksi.
            TextFormField(
              // Hubungkan kotak ketik ini ke _titleC supaya teksnya bisa dibaca di _submit() dan diisi saat Edit.
              controller: _titleC,
              // Pengaturan tampilan kotak input.
              decoration: const InputDecoration(
                // Teks label yang naik ke atas saat kolom diklik.
                labelText: 'Nama Transaksi (misal: Belanja Sayur)',
                // Garis tepi kotak penuh di sekeliling input.
                border: OutlineInputBorder(),
              ),
              // Aturan validasi saat _submit() memanggil validate():
              // v adalah teks yang diketik user. Kalau null ATAU setelah di-trim panjangnya kurang dari 3 huruf,
              // kembalikan pesan error. Kalau lolos, kembalikan null (di Flutter, return null di validator artinya VALID/LOLOS).
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Minimal 3 karakter'
                  : null,
            ),
            // Jarak vertikal 16 piksel ke kolom berikutnya.
            const SizedBox(height: 16),
            // Kolom input Nominal uang.
            TextFormField(
              // Hubungkan ke _amountC agar nilainya bisa dibaca saat menyimpan atau diisi otomatis saat Edit.
              controller: _amountC,
              // Paksa keyboard HP yang muncul adalah keypad angka saja.
              keyboardType: TextInputType.number,
              // Tampilan kotak input nominal.
              decoration: const InputDecoration(
                // Teks label kolom.
                labelText: 'Nominal (Rp)',
                // Awalan tulisan "Rp " yang otomatis muncul di depan angka yang diketik user.
                prefixText: 'Rp ',
                // Garis kotak penuh.
                border: OutlineInputBorder(),
              ),
              // Aturan validasi nominal saat tombol Simpan ditekan.
              validator: (v) {
                // double.tryParse mencoba mengubah teks jadi angka tanpa bikin crash (kalau isinya bukan angka, hasilnya null).
                // 'v ?? ""' artinya kalau v null, ganti dengan teks kosong '' sebelum diproses.
                final numVal = double.tryParse(v ?? '');
                // Tolak jika bukan angka (null) ATAU angkanya 0 / negatif (<= 0).
                if (numVal == null || numVal <= 0) {
                  // Mengembalikan teks string berarti VALIDASI GAGAL dan teks ini tampil merah di bawah kotak input.
                  return 'Masukkan nominal lebih dari 0';
                }
                // return null berarti validasi LOLOS tanpa error.
                return null;
              },
            ),
            // Jarak vertikal 16 piksel ke dropdown kategori.
            const SizedBox(height: 16),
            // Dropdown pilihan Kategori yang menampilkan ikon dan warna khas tiap kategori.
            DropdownButtonFormField<String>(
              // Kategori yang sedang terpilih saat ini di dropdown.
              value: _category,
              // Tampilan kotak dropdown agar seragam dengan kolom input teks di atasnya.
              decoration: const InputDecoration(
                // Teks label di pojok kiri atas kotak.
                labelText: 'Kategori',
                // Garis tepi kotak penuh.
                border: OutlineInputBorder(),
              ),
              // '.map((c) => ...)' mengubah setiap nama kategori String di list 'categories' menjadi 1 baris menu dropdown.
              // '.toList()' mengubah hasil map menjadi List karena parameter 'items' wajib menerima List<DropdownMenuItem>.
              items: categories
                  .map(
                    (c) => DropdownMenuItem(
                      // Nilai internal item dropdown ini (nama kategori String itu sendiri).
                      value: c,
                      // Tampilan 1 baris menu: ikon berwarna di kiri + spasi + nama kategori di kanan.
                      child: Row(
                        children: [
                          // Ambil ikon yang cocok untuk kategori 'c' dari AppFormatters.
                          Icon(
                            AppFormatters.categoryIcon(c),
                            // Ukuran ikon sedikit lebih kecil (20) supaya proporsional dengan teks.
                            size: 20,
                            // Ambil warna khas yang cocok untuk kategori 'c' dari AppFormatters.
                            color: AppFormatters.categoryColor(c),
                          ),
                          // Jarak horizontal 10 piksel antara ikon dan nama kategori.
                          const SizedBox(width: 10),
                          // Tampilkan nama kategori dengan font DM Sans.
                          CustomText(c),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              // Jalan saat user memilih salah satu kategori di dropdown.
              // 'v!' artinya kita yakin nilai yang dipilih tidak null; setState() memperbarui tampilan dropdown.
              onChanged: (v) => setState(() => _category = v!),
            ),
            // Jarak vertikal 16 piksel ke baris pilih tanggal.
            const SizedBox(height: 16),
            // Baris interaktif untuk memilih Tanggal Transaksi (memakai ListTile agar rapi & gampang diketuk).
            ListTile(
              // Hilangkan jarak kiri-kanan bawaan ListTile supaya rata sejajar dengan kotak input di atasnya.
              contentPadding: EdgeInsets.zero,
              // Judul baris.
              title: const CustomText('Tanggal Transaksi'),
              // Subjudul menampilkan tanggal terpilih yang diformat bahasa Indonesia (contoh: "22 Des 2026").
              subtitle: CustomText(AppFormatters.tanggal(_selectedDate)),
              // Ikon kalender di ujung kanan baris sebagai penanda bisa diklik.
              trailing: const Icon(Icons.calendar_today),
              // 'async' dibutuhkan karena kita harus menunggu (await) user selesai memilih tanggal di popup kalender.
              onTap: () async {
                // Buka popup kalender bawaan Flutter dan tunggu hasilnya di variabel 'picked' (null jika user tekan Batal).
                final picked = await showDatePicker(
                  // Konteks halaman tempat dialog kalender ditampilkan.
                  context: context,
                  // Tanggal yang langsung disorot saat kalender dibuka (tanggal terpilih saat ini).
                  initialDate: _selectedDate,
                  // Batas paling awal tanggal yang boleh dipilih (tahun 2023).
                  firstDate: DateTime(2023),
                  // Batas paling akhir tanggal yang boleh dipilih (tahun 2030).
                  lastDate: DateTime(2030),
                );
                // Hanya ubah _selectedDate jika user benar-benar memilih tanggal (tidak menekan Batal/tutup popup).
                if (picked != null) setState(() => _selectedDate = picked);
              },
            ),
            // Jarak vertikal 12 piksel ke kolom catatan.
            const SizedBox(height: 12),
            // Kolom input Catatan Tambahan (tidak diberi validator karena bersifat opsional / boleh kosong).
            TextFormField(
              // Hubungkan ke _noteC agar nilainya ikut disimpan & terisi otomatis saat mode Edit.
              controller: _noteC,
              // Tinggi kotak cukup untuk 2 baris teks sekaligus agar nyaman mengetik keterangan agak panjang.
              maxLines: 2,
              // Tampilan kotak input catatan.
              decoration: const InputDecoration(
                // Teks label yang memberi tahu user bahwa kolom ini boleh dikosongkan.
                labelText: 'Catatan Tambahan (Opsional)',
                // Garis tepi kotak penuh.
                border: OutlineInputBorder(),
              ),
            ),
            // Jarak vertikal agak lega (24 piksel) sebelum tombol aksi utama.
            const SizedBox(height: 24),
            // Tombol Simpan / Perbarui utama lengkap dengan ikon disket di kirinya.
            ElevatedButton.icon(
              // Saat ditekan, jalankan fungsi _submit() (validasi form -> bentuk TransactionModel -> simpan).
              onPressed: _submit,
              // Ikon simpan di sebelah kiri teks tombol.
              icon: const Icon(Icons.save),
              // Teks tombol menyesuaikan mode: 'Simpan Catatan' (Tambah Baru) atau 'Perbarui Catatan' (Edit).
              label: CustomText(
                _editingTx == null ? 'Simpan Catatan' : 'Perbarui Catatan',
                // Ketebalan huruf agak tebal agar tombol utama menonjol.
                fontWeight: FontWeight.w600,
              ),
              // Perbesar tinggi bagian dalam tombol (padding atas-bawah 14) agar nyaman ditekan jari.
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
