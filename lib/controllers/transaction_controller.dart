// ============================================================================
// KONSEP DASAR — APA ITU OFFLINE-FIRST & STATE REAKTIF (.obs)?
//   - Offline-First artinya aplikasi selalu menyimpan/menghapus data di HP (SQLite) dulu supaya
//     tetap lancar walau tanpa sinyal (misal di pasar), lalu otomatis sinkron ke Cloud Firestore saat online.
//   - State Reaktif (.obs) artinya list 'transactions' terus dipantau oleh GetX; begitu 1 transaksi
//     ditambah/diubah/dihapus, angka saldo, riwayat, dan grafik langsung ikut berubah tanpa setState manual.
//
// RINGKASAN FILE: lib/controllers/transaction_controller.dart
// Peran: Otak utama pengelolaan transaksi (CRUD, hitung saldo, offline-first SQLite, & auto-sync Firestore).
// Terhubung dengan:
//   - home_binding.dart (mendaftarkan controller ini saat masuk Home)
//   - local_db_service.dart & firestore_service.dart (database HP & server cloud)
//   - home_view.dart, transaction_history_view.dart, transaction_form_view.dart, report_controller.dart
//
// VERSI SIMPEL (KALAU DITANYA DOSEN — CUKUP HAFAL 3 POIN INI!):
//   1. Simpan list transaksi di 'transactions.obs' -> saldo, grafik, dan riwayat otomatis update.
//   2. Prinsip Offline-First: tiap simpan/hapus masuk SQLite di HP dulu, baru coba ke Firestore (timeout 5 detik).
//   3. Auto-Sync: pantau internet lewat Connectivity; begitu online lagi, urut:
//      (a) hapus pending_deletes -> (b) unggah isSynced=0 -> (c) tarik Firestore -> (d) bersihkan data yg dihapus di cloud.
//
// KAMUS SIMBOL DI FILE INI:
//   - '.where(...)' : saring data yang cocok syarat saja (misal hanya 'income')
//   - '.fold(0, (sum, t) => sum + t.amount)' : jumlahkan semua nominal mulai dari 0
//   - '.timeout(Duration(seconds: 5))' : kalau server tidak nyaut 5 detik, anggap offline biar app nggak macet
// ============================================================================

// Ambil dart:async untuk StreamSubscription (menyimpan pemantau koneksi internet biar bisa dimatikan).
import 'dart:async';
// Ambil connectivity_plus untuk mengecek dan memantau status internet HP (Wi-Fi/Seluler/Offline).
import 'package:connectivity_plus/connectivity_plus.dart';
// Ambil firebase_auth untuk mengambil kode akun (UID) user yang lagi login.
import 'package:firebase_auth/firebase_auth.dart';
// Ambil Material untuk warna, ikon, dan jarak pinggir snackbar.
import 'package:flutter/material.dart';
// Ambil GetX untuk GetxController, .obs, Get.back(), dan Get.snackbar().
import 'package:get/get.dart';
// Ambil cetakan data TransactionModel.
import '../models/transaction_model.dart';
// Ambil service database online Cloud Firestore.
import '../services/firestore_service.dart';
// Ambil service database HP SQLite.
import '../services/local_db_service.dart';
// Ambil warna tema aplikasi.
import '../utils/app_theme.dart';

// Class TransactionController memegang semua daftar transaksi user aktif & menyinkronkannya secara offline-first.
class TransactionController extends GetxController {
  // Sambungan ke database lokal HP (SQLite - file homely.db).
  final LocalDbService _localDb = LocalDbService();
  // Sambungan ke database cloud online (Cloud Firestore).
  final FirestoreService _firestore = FirestoreService();

  // Warna oranye (kode hex 0xFFD97706) untuk snackbar kalau data disimpan/dihapus saat offline.
  static const Color _offlineColor = Color(0xFFD97706);

  // Penyimpan "telinga pemantau sinyal internet"; tanda '?' = boleh null.
  // Disimpan ke variabel supaya nanti bisa di-cancel() di onClose() saat logout (cegah kebocoran RAM).
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  // Daftar semua transaksi user (.obs = variabel reaktif GetX; setiap isinya berubah, Beranda/Riwayat/Laporan otomatis update).
  var transactions = <TransactionModel>[].obs;
  // Penanda apakah aplikasi sedang memuat/menyinkronkan data (agar tidak jalan 2 kali bersamaan).
  var isLoading = false.obs;
  // Menyimpan pesan error jika gagal memuat data (dibaca oleh ErrorStateWidget).
  var errorMessage = ''.obs;

  // Getter _uid: mengambil kode unik akun (UID) Firebase user yang sedang login; '?.' & '?? ""' mencegah crash jika null.
  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Perhitungan otomatis untuk Dashboard
  // Getter totalIncome: saring transaksi yang 'type' == 'income', lalu jumlahkan nominalnya mulai dari 0 dengan .fold().
  double get totalIncome => transactions
      .where((t) => t.type == 'income')
      .fold(0, (sum, t) => sum + t.amount);

  // Getter totalExpense: saring transaksi yang 'type' == 'expense', lalu jumlahkan nominalnya mulai dari 0 dengan .fold().
  double get totalExpense => transactions
      .where((t) => t.type == 'expense')
      .fold(0, (sum, t) => sum + t.amount);

  // Getter balance: sisa saldo dihitung otomatis dari total pemasukan dikurangi total pengeluaran.
  double get balance => totalIncome - totalExpense;

  // Lifecycle onInit: otomatis dijalankan GetX sekali begitu TransactionController dibuat (saat masuk Home).
  // Langsung memuat data lokal/cloud & memasang pemantau internet agar auto-sync jalan otomatis begitu sinyal kembali.
  @override
  void onInit() {
    // Wajib panggil onInit() class induk dulu.
    super.onInit();
    // 1. Muat catatan awal dari SQLite di HP, lalu sinkronkan ke Firestore jika internet aktif.
    loadTransactions();
    // 2. Pasang listener real-time ke perubahan sinyal HP (Wi-Fi / data seluler / mode pesawat).
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      // '.any(...)' mengembalikan true jika minimal ada 1 jalur koneksi aktif selain ConnectivityResult.none.
      final online = results.any((r) => r != ConnectivityResult.none);
      // Begitu HP kembali online DAN tidak sedang dalam proses memuat data, langsung jalankan sinkronisasi otomatis!
      if (online && !isLoading.value) {
        loadTransactions();
      }
    });
  }

  // Lifecycle onClose: otomatis dijalankan GetX saat logout (controller dihapus dari memori).
  @override
  void onClose() {
    // Matikan pemantau koneksi internet ('?.' = hanya dipanggil kalau _connSub tidak null).
    _connSub?.cancel();
    // Wajib panggil onClose() class induk di akhir.
    super.onClose();
  }

  // Fungsi _isOnline: mengecek status koneksi internet saat ini sekali saja (bukan listener terus-menerus).
  // Mengembalikan Future<bool>: true jika ada Wi-Fi/seluler, false jika sedang tidak ada jaringan.
  Future<bool> _isOnline() async {
    // Tunggu hasil cek status jaringan dari plugin connectivity_plus.
    final result = await Connectivity().checkConnectivity();
    // Cek apakah daftar koneksi mengandung minimal 1 jenis koneksi aktif selain 'none'.
    return result.any((r) => r != ConnectivityResult.none);
  }

  // Fungsi _showNotif: helper terpusat untuk menampilkan kotak pesan (snackbar) berwarna solid di bagian atas layar.
  // Menerima title (judul), message (isi), dan backgroundColor (hijau muda = sukses, oranye = offline, merah = gagal).
  void _showNotif(
    String title,
    String message, {
    required Color backgroundColor,
  }) {
    Get.snackbar(
      title,
      message,
      // Warna latar kotak pesan solid sesuai jenis status (sukses/offline/gagal).
      backgroundColor: backgroundColor, // Warna solid sesuai status
      // Warna teks hitam supaya kontras dan mudah dibaca di atas warna hijau muda/oranye.
      colorText: Colors.black,          // Teks hitam biar jelas terbaca
      // barBlur: 0 mematikan efek kaca blur di kotak snackbar agar warnanya pekat (tidak transparan).
      barBlur: 0,                       // Matikan efek blur biar tidak transparan
      // overlayBlur: 0 memastikan latar layar di belakang snackbar tetap tajam dan tidak ikut buram.
      overlayBlur: 0,                   // Layar belakang tetap jernih
      // Munculkan notifikasi di bagian atas layar supaya tidak menutupi tombol "+ Catat" atau navbar bawah.
      snackPosition: SnackPosition.TOP, // Muncul di atas layar
      // Jarak pinggir 16 piksel dari tepi layar.
      margin: const EdgeInsets.all(16), // Jarak dari tepi layar
      // Sudut kotak membulat 12 piksel.
      borderRadius: 12,                 // Sudut kotak membulat
      // Otomatis hilang setelah tampil selama 3 detik.
      duration: const Duration(seconds: 3), // Tampil 3 detik lalu hilang otomatis
      // Pilih ikon otomatis berdasarkan warna latar (centang = sukses, awan dicoret = offline, tanda seru = error).
      icon: Icon(
        backgroundColor == AppTheme.primary
            ? Icons.check_circle_outline
            : backgroundColor == _offlineColor
                ? Icons.cloud_off
                : Icons.error_outline,
        color: Colors.white,
      ),
    );
  }

  // Fungsi loadTransactions: dipanggil saat buka Home, pull-to-refresh, & saat internet nyala lagi (auto-sync).
  // Prinsipnya: tampilkan data HP (SQLite) dulu supaya instan, lalu jika online jalankan 4 tahap sinkronisasi dengan Firestore.
  Future<void> loadTransactions() async {
    // Pengaman: berhenti langsung jika belum ada user login (_uid kosong) ATAU sedang ada proses loading berjalan.
    if (_uid.isEmpty || isLoading.value) return;
    try {
      // Nyalakan status loading dan kosongkan pesan error lama.
      isLoading.value = true;
      errorMessage.value = '';

      // 1. Tampilkan data lokal SQLite dulu (langsung jalan walau offline)
      transactions.value = await _localDb.getTransactions(_uid);

      // 2. Jika online, sinkronkan antrean hapus, data belum terkirim, lalu tarik dari Firestore
      if (await _isOnline()) {
        // try-catch di dalam agar jika sinyal tiba-tiba putus di tengah sinkronisasi, aplikasi tetap memakai data SQLite.
        try {
          // 2a. Proses antrean hapus offline terlebih dahulu
          // Ambil semua ID transaksi yang dulu dihapus saat offline (disimpan di tabel pending_deletes).
          final pendingDeletes = await _localDb.getPendingDeletes(_uid);
          // Set<String> menyimpan ID yang masih gagal dihapus di server agar tidak langsung ketarik balik di tahap 2c.
          final remainingDeletes = <String>{};
          // Looping setiap ID yang mengantre untuk dihapus dari Cloud Firestore.
          for (final id in pendingDeletes) {
            try {
              // Kirim perintah hapus ke Firestore; timeout 5 detik mencegah layar macet jika jaringan sangat lemot.
              await _firestore
                  .deleteTransaction(_uid, id)
                  .timeout(const Duration(seconds: 5));
              // Jika berhasil terhapus di server, keluarkan ID tersebut dari antrean pending_deletes di HP.
              await _localDb.removePendingDelete(id);
            } catch (_) {
              // Jika gagal/timeout, catat di remainingDeletes agar dicoba lagi nanti & tidak ditarik ulang dari server.
              remainingDeletes.add(id);
            }
          }

          // 2b. Unggah data lokal yg belum tersinkron (isSynced = 0)
          final unsynced = await _localDb.getUnsyncedTransactions(_uid);
          // Looping setiap catatan offline lalu upload satu per satu ke Cloud Firestore.
          for (final tx in unsynced) {
            // Kirim catatan ke server (batas tunggu 5 detik).
            await _firestore
                .saveTransaction(tx)
                .timeout(const Duration(seconds: 5));
            // Setelah sukses masuk cloud, salin isi Map transaksi memakai spread operator '...' sambil menimpa 'isSynced' jadi 1.
            await _localDb.upsertTransaction(
              TransactionModel.fromMap({...tx.toMap(), 'isSynced': 1}),
            );
          }

          // 2c. Tarik data terbaru dari Firestore
          // Timeout diberi lebih lama (8 detik) karena mengambil banyak dokumen sekaligus.
          final remoteList = await _firestore
              .fetchTransactions(_uid)
              .timeout(const Duration(seconds: 8));
          // Ubah daftar dokumen server menjadi Set berisi kumpulan ID saja (.toSet()) agar pengecekan di tahap 2d super cepat.
          final remoteIds = remoteList.map((e) => e.id).toSet();

          // Simpan setiap transaksi dari server ke SQLite lokal (update jika sudah ada, tambah jika baru).
          for (final tx in remoteList) {
            // Pengaman: jangan simpan balik ID yang tadi masih gagal dihapus di tahap 2a (mencegah data "hidup lagi").
            if (!remainingDeletes.contains(tx.id)) {
              await _localDb.upsertTransaction(tx);
            }
          }

          // 2d. Hapus data lokal yg sudah pernah sinkron tapi terhapus di cloud
          // Misalnya transaksi dihapus dari HP lain atau langsung dari Firebase Console.
          await _localDb.deleteSyncedNotIn(_uid, remoteIds);
        } catch (_) {
          // Tetap gunakan data lokal SQLite jika koneksi putus di tengah sinkronisasi
        }

        // Ambil ulang data paling baru hasil sinkronisasi dari SQLite lalu perbarui list reaktif 'transactions' di layar.
        transactions.value = await _localDb.getTransactions(_uid);
      }
    } catch (e) {
      // Kalau terjadi error tak terduga saat membaca SQLite, simpan pesan agar ditampilkan oleh ErrorStateWidget.
      errorMessage.value = 'Gagal memuat data: $e';
    } finally {
      // finally SELALU dijalankan (baik sukses maupun gagal) untuk memastikan indikator loading selalu mati.
      isLoading.value = false;
    }
  }

  // Fungsi saveTransaction: dipanggil dari TransactionFormView saat user menekan Simpan / Perbarui.
  // Menerima TransactionModel tx; selalu tulis ke HP dulu (isSynced = 0), lalu coba unggah ke Firestore jika online.
  Future<void> saveTransaction(TransactionModel tx) async {
    try {
      // 1. Simpan dulu ke SQLite sebagai belum sinkron (0)
      // Spread operator '{...tx.toMap(), 'isSynced': 0}' menyalin semua kolom transaksi lalu memaksa 'isSynced' bernilai 0.
      final localTx = TransactionModel.fromMap({...tx.toMap(), 'isSynced': 0});
      // Tulis ke database HP (upsert = insert kalau ID baru, update kalau ID sudah ada / mode Edit).
      await _localDb.upsertTransaction(localTx);

      // 2. Coba kirim ke Firestore jika online
      // Penanda apakah transaksi berhasil sampai ke server cloud atau masih tersimpan offline di HP saja.
      bool synced = false;
      if (await _isOnline()) {
        try {
          // Kirim ke Firestore dengan batas tunggu 5 detik agar user tidak menunggu lama saat Wi-Fi lemot.
          await _firestore
              .saveTransaction(localTx)
              .timeout(const Duration(seconds: 5));
          // Berhasil masuk server -> ubah status di SQLite menjadi isSynced = 1 (sudah sinkron).
          await _localDb.upsertTransaction(
            TransactionModel.fromMap({...tx.toMap(), 'isSynced': 1}),
          );
          synced = true;
        } catch (_) {
          // Jika server gagal/timeout, anggap belum sinkron (nanti otomatis diunggah saat online kembali).
          synced = false;
        }
      }

      // 3. Perbarui daftar UI langsung dari SQLite
      // Karena 'transactions' bertipe .obs, seluruh tampilan Beranda/Riwayat/Laporan langsung ikut berubah.
      transactions.value = await _localDb.getTransactions(_uid);
      // Tutup halaman form transaksi dan kembali ke halaman sebelumnya (Beranda/Riwayat).
      Get.back();
      // Tampilkan snackbar: hijau muda jika sudah sinkron ke cloud, oranye jika baru tersimpan offline di HP.
      _showNotif(
        synced ? 'Berhasil' : 'Tersimpan Offline',
        synced
            ? 'Catatan berhasil disimpan & tersinkron.'
            : 'Tersimpan di HP (offline). Otomatis sinkron saat online.',
        backgroundColor: synced ? const Color (0xFFA5D6A7): _offlineColor,
      );
    } catch (e) {
      // Kalau penulisan ke SQLite gagal, tampilkan snackbar merah gagal.
      _showNotif(
        'Gagal',
        'Tidak dapat menyimpan catatan.',
        backgroundColor: AppTheme.expense,
      );
    }
  }

  // Fungsi deleteTransaction: dipanggil dari TransactionFormView setelah user mengonfirmasi dialog Hapus.
  // Menerima String id transaksi; langsung hapus dari HP & layar, lalu hapus di Firestore (atau simpan ke pending_deletes jika offline).
  Future<void> deleteTransaction(String id) async {
    // Pengaman: berhenti jika tidak ada akun login.
    if (_uid.isEmpty) return;
    try {
      // 1. Hapus langsung dari SQLite dan daftar UI biar langsung hilang di layar.
      await _localDb.deleteTransaction(id);
      // Hapus juga item itu dari list reaktif di RAM agar tampilan langsung responsif tanpa menunggu server.
      transactions.removeWhere((t) => t.id == id);

      // 2. Coba hapus di Firestore jika online
      bool synced = false;
      if (await _isOnline()) {
        try {
          // Hapus dokumen di server Firestore (timeout 5 detik).
          await _firestore
              .deleteTransaction(_uid, id)
              .timeout(const Duration(seconds: 5));
          // Pastikan ID tersebut tidak tersisa di tabel antrean pending_deletes HP.
          await _localDb.removePendingDelete(id);
          synced = true;
        } catch (_) {
          synced = false;
        }
      }

      // 3. Jika offline atau gagal, masukkan ke antrean hapus biar nanti ikut terhapus di server saat online.
      if (!synced) {
        await _localDb.addPendingDelete(id, _uid);
      }

      // Tampilkan snackbar: hijau muda jika langsung terhapus di HP & cloud, oranye jika baru terhapus offline di HP.
      _showNotif(
        synced ? 'Dihapus' : 'Dihapus Offline',
        synced
            ? 'Catatan berhasil dihapus dari perangkat & cloud.'
            : 'Dihapus di HP (offline). Ikut terhapus di cloud saat online.',
        backgroundColor: synced ? const Color (0xFFA5D6A7): _offlineColor,
      );
    } catch (e) {
      // Jika terjadi kegagalan saat proses hapus lokal, tampilkan snackbar merah gagal.
      _showNotif(
        'Gagal',
        'Tidak dapat menghapus catatan.',
        backgroundColor: AppTheme.expense,
      );
    }
  }
}
