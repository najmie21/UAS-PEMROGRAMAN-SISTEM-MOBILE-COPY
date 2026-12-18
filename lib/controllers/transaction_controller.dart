import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import '../services/local_db_service.dart';

class TransactionController extends GetxController {
  final LocalDbService _localDb = LocalDbService();
  final FirestoreService _firestore = FirestoreService();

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
  }

  Future<bool> _isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  Future<void> loadTransactions() async {
    if (_uid.isEmpty) return;
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // 1. Tampilkan data lokal SQLite dulu (langsung jalan walau offline)
      transactions.value = await _localDb.getTransactions(_uid);

      // 2. Jika online, sinkronkan data lokal yg belum terkirim, lalu tarik dari Firestore
      if (await _isOnline()) {
        final unsynced = await _localDb.getUnsyncedTransactions(_uid);
        for (final tx in unsynced) {
          await _firestore.saveTransaction(tx);
          await _localDb.upsertTransaction(TransactionModel.fromMap({...tx.toMap(), 'isSynced': 1}));
        }

        final remoteList = await _firestore.fetchTransactions(_uid);
        for (final tx in remoteList) {
          await _localDb.upsertTransaction(tx);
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
      final online = await _isOnline();
      final dataToSave = TransactionModel.fromMap({...tx.toMap(), 'isSynced': online ? 1 : 0});

      await _localDb.upsertTransaction(dataToSave);
      if (online) {
        await _firestore.saveTransaction(dataToSave);
      }
      await loadTransactions();
      Get.back();
      Get.snackbar('Berhasil', online ? 'Catatan tersimpan.' : 'Tersimpan offline, akan sinkron saat online.');
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat menyimpan catatan.');
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _localDb.deleteTransaction(id);
      if (await _isOnline()) {
        await _firestore.deleteTransaction(_uid, id);
      }
      transactions.removeWhere((t) => t.id == id);
      Get.snackbar('Dihapus', 'Catatan berhasil dihapus.');
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak dapat menghapus catatan.');
    }
  }
}