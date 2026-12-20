import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import '../services/local_db_service.dart';
import '../utils/app_theme.dart';

class TransactionController extends GetxController {
  final LocalDbService _localDb = LocalDbService();
  final FirestoreService _firestore = FirestoreService();

  static const Color _offlineColor = Color(0xFFD97706);

  StreamSubscription<List<ConnectivityResult>>? _connSub;

  var transactions = <TransactionModel>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Perhitungan otomatis untuk Dashboard
  double get totalIncome => transactions
      .where((t) => t.type == 'income')
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => transactions
      .where((t) => t.type == 'expense')
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  @override
  void onInit() {
    super.onInit();
    loadTransactions();
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online && !isLoading.value) {
        loadTransactions();
      }
    });
  }

  @override
  void onClose() {
    _connSub?.cancel();
    super.onClose();
  }

  Future<bool> _isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  void _showNotif(
    String title,
    String message, {
    required Color backgroundColor,
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor,
      colorText: Colors.black,
      barBlur: 0,
      overlayBlur: 0,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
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

  Future<void> loadTransactions() async {
    if (_uid.isEmpty || isLoading.value) return;
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // 1. Tampilkan data lokal SQLite dulu (langsung jalan walau offline)
      transactions.value = await _localDb.getTransactions(_uid);

      // 2. Jika online, sinkronkan antrean hapus, data belum terkirim, lalu tarik dari Firestore
      if (await _isOnline()) {
        try {
          // 2a. Proses antrean hapus offline terlebih dahulu
          final pendingDeletes = await _localDb.getPendingDeletes(_uid);
          final remainingDeletes = <String>{};
          for (final id in pendingDeletes) {
            try {
              await _firestore
                  .deleteTransaction(_uid, id)
                  .timeout(const Duration(seconds: 5));
              await _localDb.removePendingDelete(id);
            } catch (_) {
              remainingDeletes.add(id);
            }
          }

          // 2b. Unggah data lokal yg belum tersinkron (isSynced = 0)
          final unsynced = await _localDb.getUnsyncedTransactions(_uid);
          for (final tx in unsynced) {
            await _firestore
                .saveTransaction(tx)
                .timeout(const Duration(seconds: 5));
            await _localDb.upsertTransaction(
              TransactionModel.fromMap({...tx.toMap(), 'isSynced': 1}),
            );
          }

          // 2c. Tarik data terbaru dari Firestore
          final remoteList = await _firestore
              .fetchTransactions(_uid)
              .timeout(const Duration(seconds: 8));
          final remoteIds = remoteList.map((e) => e.id).toSet();

          for (final tx in remoteList) {
            if (!remainingDeletes.contains(tx.id)) {
              await _localDb.upsertTransaction(tx);
            }
          }

          // 2d. Hapus data lokal yg sudah pernah sinkron tapi terhapus di cloud
          await _localDb.deleteSyncedNotIn(_uid, remoteIds);
        } catch (_) {
          // Tetap gunakan data lokal SQLite jika koneksi putus di tengah sinkronisasi
        }

        transactions.value = await _localDb.getTransactions(_uid);
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveTransaction(TransactionModel tx) async {
    try {
      // 1. Simpan dulu ke SQLite sebagai belum sinkron (0)
      final localTx = TransactionModel.fromMap({...tx.toMap(), 'isSynced': 0});
      await _localDb.upsertTransaction(localTx);

      // 2. Coba kirim ke Firestore jika online
      bool synced = false;
      if (await _isOnline()) {
        try {
          await _firestore
              .saveTransaction(localTx)
              .timeout(const Duration(seconds: 5));
          await _localDb.upsertTransaction(
            TransactionModel.fromMap({...tx.toMap(), 'isSynced': 1}),
          );
          synced = true;
        } catch (_) {
          synced = false;
        }
      }

      // 3. Perbarui daftar UI langsung dari SQLite
      transactions.value = await _localDb.getTransactions(_uid);
      Get.back();
      _showNotif(
        synced ? 'Berhasil' : 'Tersimpan Offline',
        synced
            ? 'Catatan berhasil disimpan & tersinkron.'
            : 'Tersimpan di HP (offline). Otomatis sinkron saat online.',
        backgroundColor: synced ? const Color (0xFFA5D6A7): _offlineColor,
      );
    } catch (e) {
      _showNotif(
        'Gagal',
        'Tidak dapat menyimpan catatan.',
        backgroundColor: AppTheme.expense,
      );
    }
  }

  Future<void> deleteTransaction(String id) async {
    if (_uid.isEmpty) return;
    try {
      // 1. Hapus langsung dari SQLite dan daftar UI
      await _localDb.deleteTransaction(id);
      transactions.removeWhere((t) => t.id == id);

      // 2. Coba hapus di Firestore jika online
      bool synced = false;
      if (await _isOnline()) {
        try {
          await _firestore
              .deleteTransaction(_uid, id)
              .timeout(const Duration(seconds: 5));
          await _localDb.removePendingDelete(id);
          synced = true;
        } catch (_) {
          synced = false;
        }
      }

      // 3. Jika offline atau gagal, masukkan ke antrean hapus
      if (!synced) {
        await _localDb.addPendingDelete(id, _uid);
      }

      _showNotif(
        synced ? 'Dihapus' : 'Dihapus Offline',
        synced
            ? 'Catatan berhasil dihapus dari perangkat & cloud.'
            : 'Dihapus di HP (offline). Ikut terhapus di cloud saat online.',
        backgroundColor: synced ? const Color (0xFFA5D6A7): _offlineColor,
      );
    } catch (e) {
      _showNotif(
        'Gagal',
        'Tidak dapat menghapus catatan.',
        backgroundColor: AppTheme.expense,
      );
    }
  }
}