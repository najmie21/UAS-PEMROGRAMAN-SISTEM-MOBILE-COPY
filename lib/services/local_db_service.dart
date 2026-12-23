// ============================================================================
// KONSEP DASAR — APA ITU SQLite & KENAPA VERSI 2?
//   - SQLite adalah database tabel kecil yang tersimpan langsung di dalam memori HP (bisa jalan tanpa internet).
//   - Versi 2 adalah nomor versi struktur tabelnya: awalnya versi 1 cuma punya tabel 'transactions',
//     lalu dinaikkan ke versi 2 lewat onUpgrade agar HP yang sudah terpasang app versi lama otomatis
//     dibuatkan tabel kedua ('pending_deletes') tanpa menghapus data transaksi lama.
//
// RINGKASAN FILE: lib/services/local_db_service.dart
// Peran: Mengelola database SQLite lokal di HP (homely.db versi 2) agar fitur inti tetap jalan saat offline.
// Terhubung dengan:
//   - transaction_model.dart (konversi objek TransactionModel <-> Map SQLite)
//   - transaction_controller.dart (memanggil simpan, baca, hapus, & antrean sinkronisasi offline)
//
// VERSI SIMPEL (KALAU DITANYA DOSEN):
//   "Ini database offline di HP bernama homely.db (versi 2). Punya 2 tabel:
//    1) transactions: menyimpan semua transaksi + penanda isSynced (0=offline, 1=online).
//    2) pending_deletes: daftar ID yang dihapus saat offline, supaya nanti ikut dihapus di Firestore."
// ============================================================================

// Ambil path untuk menggabungkan folder database HP dengan nama file 'homely.db' secara aman.
import 'package:path/path.dart';
// Ambil sqflite untuk membuka & menjalankan perintah SQLite di Android/iOS.
import 'package:sqflite/sqflite.dart';
// Ambil TransactionModel sebagai cetakan data transaksi.
import '../models/transaction_model.dart';

// Class LocalDbService mengelola 1 koneksi database SQLite dan seluruh operasi baca-tulis tabel lokal.
class LocalDbService {
  // Variabel static _db menyimpan 1 koneksi database bersama (singleton) agar tidak boros membuka-tutup file terus.
  // Tanda '?' artinya awalnya boleh null sebelum database dibuka pertama kali.
  static Database? _db;

  // Getter database: dipanggil oleh setiap method di class ini sebelum menjalankan query SQLite.
  // Jika sudah terbuka langsung dipakai ulang; jika belum, buka atau buat file 'homely.db'.
  Future<Database> get database async {
    // Jika koneksi sudah ada (_db != null), langsung kembalikan; tanda '!' memastikan nilai tidak null.
    if (_db != null) return _db!;
    // Minta sistem Android/iOS lokasi folder penyimpanan database privat milik aplikasi ini.
    final dbPath = await getDatabasesPath();
    // Gabungkan folder tersebut dengan nama file 'homely.db' (pakai join agar pemisah '/' otomatis benar di semua OS).
    final path = join(dbPath, 'homely.db');
    // Buka file database SQLite (otomatis dibuat baru jika file belum ada di HP).
    _db = await openDatabase(
      // Lokasi lengkap file database di HP.
      path,
      // Nomor versi skema tabel: dinaikkan ke 2 agar pengguna lama otomatis mendapat tabel pending_deletes via onUpgrade.
      version: 2,
      // Callback onCreate: otomatis jalan SEKALI saja saat aplikasi baru pertama kali dipasang (file DB belum ada).
      onCreate: (db, version) async {
        // Jalankan perintah SQL CREATE TABLE untuk membuat tabel utama 'transactions' berisi 9 kolom:
        // id (PK unik), userId, title, amount (desimal/REAL), type, category, date (ISO-8601), note, dan isSynced (0/1).
        await db.execute('''
          CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            userId TEXT,
            title TEXT,
            amount REAL,
            type TEXT,
            category TEXT,
            date TEXT,
            note TEXT,
            isSynced INTEGER
          )
        ''');
        // Buat juga tabel kedua 'pending_deletes' untuk menampung ID transaksi yang dihapus saat offline.
        await _createPendingDeletesTable(db);
      },
      // Callback onUpgrade: otomatis jalan jika di HP user sudah terpasang homely.db versi lebih lama (< 2).
      onUpgrade: (db, oldVersion, newVersion) async {
        // Kalau versi lama kurang dari 2, tambahkan tabel pending_deletes tanpa menghapus data tabel transactions lama.
        if (oldVersion < 2) {
          await _createPendingDeletesTable(db);
        }
      },
    );
    // Kembalikan koneksi database yang sudah siap dipakai.
    return _db!;
  }

  // Fungsi internal _createPendingDeletesTable: dipanggil oleh onCreate & onUpgrade agar tidak duplikasi query SQL.
  // IF NOT EXISTS = buat tabel hanya kalau belum ada (aman dijalankan ulang tanpa error).
  Future<void> _createPendingDeletesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pending_deletes (
        id TEXT PRIMARY KEY,
        userId TEXT
      )
    ''');
  }

  // Fungsi upsertTransaction (Update + Insert): dipakai untuk Tambah Baru, Edit, sekaligus simpan hasil tarik Firestore.
  // ConflictAlgorithm.replace artinya: kalau 'id' sudah ada di tabel, otomatis timpa baris lama dengan data baru.
  Future<void> upsertTransaction(TransactionModel tx) async {
    // Tunggu sampai koneksi database SQLite siap.
    final db = await database;
    await db.insert(
      // Nama tabel tujuan.
      'transactions',
      // Ubah objek TransactionModel menjadi Map<String, dynamic> sesuai nama kolom tabel.
      tx.toMap(),
      // Jika terjadi bentrok PRIMARY KEY (id sama), langsung ganti baris lama.
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Fungsi getTransactions: membaca semua catatan milik 1 user saja, diurutkan dari tanggal terbaru.
  Future<List<TransactionModel>> getTransactions(String userId) async {
    final db = await database;
    // Query SELECT * FROM transactions WHERE userId = ? ORDER BY date DESC.
    // Tanda '?' + whereArgs dipakai agar input aman dari celah SQL injection.
    final maps = await db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    // '.map((e) => ...).toList()' mengubah setiap baris Map hasil SQLite menjadi objek TransactionModel siap pakai.
    return maps.map((e) => TransactionModel.fromMap(e)).toList();
  }

  // Fungsi getUnsyncedTransactions: mencari seluruh data lokal milik user yang belum terkirim ke Firestore (isSynced = 0).
  Future<List<TransactionModel>> getUnsyncedTransactions(String userId) async {
    final db = await database;
    // Saring dua syarat sekaligus: harus milik userId ini DAN kolom isSynced bernilai 0 (masih offline).
    final maps = await db.query(
      'transactions',
      where: 'userId = ? AND isSynced = 0',
      whereArgs: [userId],
    );
    // Ubah baris Map menjadi List<TransactionModel>.
    return maps.map((e) => TransactionModel.fromMap(e)).toList();
  }

  // Fungsi deleteTransaction: menghapus 1 baris transaksi secara permanen dari tabel lokal berdasarkan ID-nya.
  Future<void> deleteTransaction(String id) async {
    final db = await database;
    // DELETE FROM transactions WHERE id = ?
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // Antrean hapus saat offline agar tidak muncul kembali dari Firestore
  // Fungsi addPendingDelete: mencatat ID transaksi yang dihapus saat offline supaya nanti ikut dihapus dari server saat online.
  Future<void> addPendingDelete(String id, String userId) async {
    final db = await database;
    // Simpan pasangan id & userId ke tabel pending_deletes (replace jika ID sama sudah pernah masuk antrean).
    await db.insert(
      'pending_deletes',
      {'id': id, 'userId': userId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Fungsi getPendingDeletes: mengambil daftar ID transaksi yang sedang menunggu dihapus di Cloud Firestore.
  Future<List<String>> getPendingDeletes(String userId) async {
    final db = await database;
    // Ambil kolom 'id' saja biar hemat memori untuk akun user yang sedang login.
    final maps = await db.query(
      'pending_deletes',
      columns: ['id'],
      where: 'userId = ?',
      whereArgs: [userId],
    );
    // Ambil nilai kolom 'id' dari tiap baris Map dan ubah jadi List<String>.
    return maps.map((e) => e['id'] as String).toList();
  }

  // Fungsi removePendingDelete: mencoret 1 ID dari antrean setelah dokumennya sukses terhapus di Firestore.
  Future<void> removePendingDelete(String id) async {
    final db = await database;
    // DELETE FROM pending_deletes WHERE id = ?
    await db.delete('pending_deletes', where: 'id = ?', whereArgs: [id]);
  }

  // Bersihkan data lokal yg sudah pernah sinkron jika terhapus di cloud
  // Fungsi deleteSyncedNotIn: menyamakan HP dengan cloud — jika transaksi dihapus dari perangkat lain/console Firestore, ikut hapus di sini.
  Future<void> deleteSyncedNotIn(String userId, Set<String> remoteIds) async {
    final db = await database;
    // PENTING: hanya ambil data lokal yang isSynced = 1 (sudah pernah naik ke cloud).
    // Data offline (isSynced = 0) TIDAK disentuh supaya tidak hilang sebelum sempat diunggah.
    final localSynced = await db.query(
      'transactions',
      columns: ['id'],
      where: 'userId = ? AND isSynced = 1',
      whereArgs: [userId],
    );
    // Periksa satu per satu ID lokal terhadap Set remoteIds dari Firestore.
    for (final row in localSynced) {
      // Ambil teks ID baris tersebut.
      final id = row['id'] as String;
      // Tanda '!' = TIDAK: jika ID lokal sudah tidak ditemukan di server Firestore, hapus juga dari SQLite HP.
      if (!remoteIds.contains(id)) {
        await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
      }
    }
  }
}
