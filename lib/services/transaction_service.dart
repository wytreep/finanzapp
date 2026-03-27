import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/transaction_model.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _transactionsRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('transactions');
  }

  Future<String> addTransaction(TransactionModel transaction) async {
    try {
      final docRef = _transactionsRef(transaction.userId).doc();
      final transactionWithId = transaction.copyWith(id: docRef.id);
      await docRef.set(transactionWithId.toMap());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw Exception('Error al agregar transaccion: ${e.message}');
    } catch (e) {
      throw Exception('Error al agregar transaccion: $e');
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await _transactionsRef(transaction.userId)
          .doc(transaction.id)
          .update(transaction.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Error al actualizar transaccion: ${e.message}');
    } catch (e) {
      throw Exception('Error al actualizar transaccion: $e');
    }
  }

  Future<void> deleteTransaction(String userId, String id) async {
    try {
      await _transactionsRef(userId).doc(id).delete();
    } on FirebaseException catch (e) {
      throw Exception('Error al eliminar transaccion: ${e.message}');
    } catch (e) {
      throw Exception('Error al eliminar transaccion: $e');
    }
  }

  Stream<List<TransactionModel>> getTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    try {
      Query<Map<String, dynamic>> query =
          _transactionsRef(userId).orderBy('date', descending: true);

      if (startDate != null) {
        query = query.where(
          'date',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
        );
      }

      if (endDate != null) {
        query = query.where(
          'date',
          isLessThanOrEqualTo: Timestamp.fromDate(endDate),
        );
      }

      return query.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      throw Exception('Error al obtener transacciones: $e');
    }
  }

  Stream<List<TransactionModel>> getTransactionsByCategory(
    String userId,
    String categoryId,
  ) {
    try {
      return _transactionsRef(userId)
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('date', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      throw Exception('Error al obtener transacciones por categoria: $e');
    }
  }

  Stream<List<TransactionModel>> getMonthlyTransactions(
    String userId,
    int month,
    int year,
  ) {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

      return _transactionsRef(userId)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date',
              isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('date', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      throw Exception('Error al obtener transacciones mensuales: $e');
    }
  }
}
