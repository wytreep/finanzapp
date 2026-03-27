import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/budget_model.dart';

class BudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _budgetsRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('budgets');
  }

  Stream<List<BudgetModel>> getBudgets(
    String userId,
    int month,
    int year,
  ) {
    try {
      return _budgetsRef(userId)
          .where('month', isEqualTo: month)
          .where('year', isEqualTo: year)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => BudgetModel.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      throw Exception('Error al obtener presupuestos: $e');
    }
  }

  Future<String> setBudget(BudgetModel budget) async {
    try {
      final existing = await _budgetsRef(budget.userId)
          .where('categoryId', isEqualTo: budget.categoryId)
          .where('month', isEqualTo: budget.month)
          .where('year', isEqualTo: budget.year)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        final existingDoc = existing.docs.first;
        await existingDoc.reference.update({
          'limit': budget.limit,
          'categoryName': budget.categoryName,
        });
        return existingDoc.id;
      }

      final docRef = _budgetsRef(budget.userId).doc();
      final budgetWithId = budget.copyWith(id: docRef.id);
      await docRef.set(budgetWithId.toMap());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw Exception('Error al establecer presupuesto: ${e.message}');
    } catch (e) {
      throw Exception('Error al establecer presupuesto: $e');
    }
  }

  Future<void> updateBudget(BudgetModel budget) async {
    try {
      await _budgetsRef(budget.userId)
          .doc(budget.id)
          .update(budget.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Error al actualizar presupuesto: ${e.message}');
    } catch (e) {
      throw Exception('Error al actualizar presupuesto: $e');
    }
  }

  Future<void> deleteBudget(String userId, String id) async {
    try {
      await _budgetsRef(userId).doc(id).delete();
    } on FirebaseException catch (e) {
      throw Exception('Error al eliminar presupuesto: ${e.message}');
    } catch (e) {
      throw Exception('Error al eliminar presupuesto: $e');
    }
  }

  Future<void> updateBudgetSpent(
    String userId,
    String categoryId,
    int month,
    int year,
    double amount,
  ) async {
    try {
      final snapshot = await _budgetsRef(userId)
          .where('categoryId', isEqualTo: categoryId)
          .where('month', isEqualTo: month)
          .where('year', isEqualTo: year)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return;

      final budgetDoc = snapshot.docs.first;
      await budgetDoc.reference.update({
        'spent': FieldValue.increment(amount),
      });
    } on FirebaseException catch (e) {
      throw Exception(
          'Error al actualizar gasto del presupuesto: ${e.message}');
    } catch (e) {
      throw Exception('Error al actualizar gasto del presupuesto: $e');
    }
  }
}
