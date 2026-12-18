class TransactionModel {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final String type; // 'income' atau 'expense'
  final String category; // 'Dapur', 'Tagihan', 'Anak', 'Arisan', 'Bulanan', dll
  final DateTime date;
  final String note;
  final int isSynced; // 1 = sudah sinkron ke Firestore, 0 = baru di lokal SQLite

  TransactionModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
    this.isSynced = 0,
  });

  // Konversi untuk SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
      'isSynced': isSynced,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      userId: map['userId'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      type: map['type'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      note: map['note'] ?? '',
      isSynced: map['isSynced'] ?? 1,
    );
  }

  // Konversi untuk Cloud Firestore (tanpa kolom isSynced)
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
    };
  }
}