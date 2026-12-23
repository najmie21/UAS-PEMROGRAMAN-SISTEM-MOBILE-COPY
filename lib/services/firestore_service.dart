// ============================================================================
// KONSEP DASAR — APA ITU CLOUD FIRESTORE?
//   - Firestore adalah database online (cloud) milik Firebase berbentuk Koleksi -> Dokumen (NoSQL, mirip folder & file JSON).
//   - Di sini tiap akun punya subkoleksi sendiri: users/{uid}/transactions/{id}, jadi data aman di server
//     (tidak hilang walau ganti HP) dan tidak pernah tercampur dengan akun orang lain.
//
// RINGKASAN FILE: lib/services/firestore_service.dart
// Peran: Menangani seluruh operasi CRUD (simpan, ambil, hapus) transaksi ke database online Cloud Firestore.
// Terhubung dengan:
//   - transaction_model.dart (memakai toFirestore() dan fromMap())
//   - transaction_controller.dart (memanggil service ini saat perangkat online)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "File ini khusus kirim, ambil, dan hapus data transaksi di Cloud Firestore
//    pada jalur users -> (uid user) -> transactions -> (id transaksi)."
//
// KAMUS SIMBOL DI FILE INI:
//   - '=>'        : singkatan dari { return ...; } (langsung kembalikan hasilnya)
//   - 'Future' + 'async' + 'await' : proses butuh waktu tunggu ke internet, tunggu sampai beres dulu
//   - '{...data, ...}' : tanda titik tiga (...) menyalin semua isi 'data', lalu menambah field baru
// ============================================================================

// Ambil cloud_firestore untuk akses ke database online Firebase Firestore.
import 'package:cloud_firestore/cloud_firestore.dart';
// Ambil TransactionModel sebagai cetakan data transaksi.
import '../models/transaction_model.dart';

// Class FirestoreService mengatur folder koleksi users/{userId}/transactions di Cloud Firestore.
class FirestoreService {
  // Sambungan utama ke server database Cloud Firestore.
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fungsi internal _userTxRef: membuat alamat referensi ke subkoleksi transaksi milik 1 user tertentu.
  // Polanya: users/{userId}/transactions -> sehingga data antar akun selalu terpisah rapi.
  CollectionReference _userTxRef(String userId) =>
      _firestore.collection('users').doc(userId).collection('transactions');

  // Fungsi saveTransaction: menyimpan transaksi baru, mengedit transaksi lama, atau mengunggah catatan offline.
  // .doc(tx.id).set(...) memastikan ID dokumen di server SAMA PERSIS dengan ID di SQLite HP (mencegah data dobel).
  // tx.toFirestore() membuang kolom lokal 'isSynced' karena tidak relevan di server.
  Future<void> saveTransaction(TransactionModel tx) async {
    await _userTxRef(tx.userId).doc(tx.id).set(tx.toFirestore());
  }

  // Fungsi fetchTransactions: menarik seluruh transaksi milik user dari Firestore (dipanggil saat sinkronisasi online).
  Future<List<TransactionModel>> fetchTransactions(String userId) async {
    // Query ke subkoleksi user, urutkan dari tanggal paling baru (descending: true), lalu tunggu hasilnya (.get()).
    final snapshot = await _userTxRef(userId).orderBy('date', descending: true).get();
    // '.map((doc) { ... }).toList()' mengubah setiap dokumen Firestore menjadi objek TransactionModel.
    return snapshot.docs.map((doc) {
      // Ambil seluruh pasangan key-value dokumen sebagai Map<String, dynamic>.
      final data = doc.data() as Map<String, dynamic>;
      // Spread operator '...data' menyalin semua field server, lalu menambahkan 'isSynced': 1
      // karena data yang diambil langsung dari server pasti sudah dalam keadaan sinkron.
      return TransactionModel.fromMap({...data, 'isSynced': 1});
    }).toList();
  }

  // Fungsi deleteTransaction: menghapus 1 dokumen transaksi di server Firestore berdasarkan userId & ID dokumennya.
  Future<void> deleteTransaction(String userId, String id) async {
    await _userTxRef(userId).doc(id).delete();
  }
}
