import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaction_model.dart';

class LocalDbService {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'homely.db');
    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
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
        await _createPendingDeletesTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createPendingDeletesTable(db);
        }
      },
    );
    return _db!;
  }

  Future<void> _createPendingDeletesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pending_deletes (
        id TEXT PRIMARY KEY,
        userId TEXT
      )
    ''');
  }

  Future<void> upsertTransaction(TransactionModel tx) async {
    final db = await database;
    await db.insert(
      'transactions',
      tx.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TransactionModel>> getTransactions(String userId) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return maps.map((e) => TransactionModel.fromMap(e)).toList();
  }

  Future<List<TransactionModel>> getUnsyncedTransactions(String userId) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'userId = ? AND isSynced = 0',
      whereArgs: [userId],
    );
    return maps.map((e) => TransactionModel.fromMap(e)).toList();
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // Antrean hapus saat offline agar tidak muncul kembali dari Firestore
  Future<void> addPendingDelete(String id, String userId) async {
    final db = await database;
    await db.insert(
      'pending_deletes',
      {'id': id, 'userId': userId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<String>> getPendingDeletes(String userId) async {
    final db = await database;
    final maps = await db.query(
      'pending_deletes',
      columns: ['id'],
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return maps.map((e) => e['id'] as String).toList();
  }

  Future<void> removePendingDelete(String id) async {
    final db = await database;
    await db.delete('pending_deletes', where: 'id = ?', whereArgs: [id]);
  }

  // Bersihkan data lokal yg sudah pernah sinkron jika terhapus di cloud
  Future<void> deleteSyncedNotIn(String userId, Set<String> remoteIds) async {
    final db = await database;
    final localSynced = await db.query(
      'transactions',
      columns: ['id'],
      where: 'userId = ? AND isSynced = 1',
      whereArgs: [userId],
    );
    for (final row in localSynced) {
      final id = row['id'] as String;
      if (!remoteIds.contains(id)) {
        await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
      }
    }
  }
}

