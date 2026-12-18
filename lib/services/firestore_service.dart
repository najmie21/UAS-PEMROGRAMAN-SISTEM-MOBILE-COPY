import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _userTxRef(String userId) =>
      _firestore.collection('users').doc(userId).collection('transactions');

  Future<void> saveTransaction(TransactionModel tx) async {
    await _userTxRef(tx.userId).doc(tx.id).set(tx.toFirestore());
  }

  Future<List<TransactionModel>> fetchTransactions(String userId) async {
    final snapshot = await _userTxRef(userId).orderBy('date', descending: true).get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return TransactionModel.fromMap({...data, 'isSynced': 1});
    }).toList();
  }

  Future<void> deleteTransaction(String userId, String id) async {
    await _userTxRef(userId).doc(id).delete();
  }
}