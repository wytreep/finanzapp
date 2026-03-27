import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _categoriesRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('categories');
  }

  Stream<List<CategoryModel>> getCategories(String userId) {
    try {
      return _categoriesRef(userId)
          .orderBy('name')
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => CategoryModel.fromMap(doc.data()))
            .toList();
      });
    } catch (e) {
      throw Exception('Error al obtener categorias: $e');
    }
  }

  Future<String> addCategory(CategoryModel category) async {
    try {
      final docRef = _categoriesRef(category.userId).doc();
      final categoryWithId = category.copyWith(id: docRef.id);
      await docRef.set(categoryWithId.toMap());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw Exception('Error al agregar categoria: ${e.message}');
    } catch (e) {
      throw Exception('Error al agregar categoria: $e');
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    try {
      await _categoriesRef(category.userId)
          .doc(category.id)
          .update(category.toMap());
    } on FirebaseException catch (e) {
      throw Exception('Error al actualizar categoria: ${e.message}');
    } catch (e) {
      throw Exception('Error al actualizar categoria: $e');
    }
  }

  Future<void> deleteCategory(String userId, String id) async {
    try {
      await _categoriesRef(userId).doc(id).delete();
    } on FirebaseException catch (e) {
      throw Exception('Error al eliminar categoria: ${e.message}');
    } catch (e) {
      throw Exception('Error al eliminar categoria: $e');
    }
  }

  Future<void> initializeDefaultCategories(String userId) async {
    try {
      final snapshot = await _categoriesRef(userId).limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      final batch = _firestore.batch();

      final defaultExpenseCategories = [
        {'name': 'Alimentacion', 'icon': 'restaurant', 'color': '#FF5722'},
        {'name': 'Transporte', 'icon': 'directions_car', 'color': '#2196F3'},
        {'name': 'Vivienda', 'icon': 'home', 'color': '#4CAF50'},
        {'name': 'Entretenimiento', 'icon': 'movie', 'color': '#9C27B0'},
        {'name': 'Salud', 'icon': 'local_hospital', 'color': '#F44336'},
        {'name': 'Educacion', 'icon': 'school', 'color': '#3F51B5'},
        {'name': 'Ropa', 'icon': 'checkroom', 'color': '#E91E63'},
        {'name': 'Servicios', 'icon': 'receipt_long', 'color': '#607D8B'},
        {'name': 'Otros gastos', 'icon': 'more_horiz', 'color': '#795548'},
      ];

      final defaultIncomeCategories = [
        {'name': 'Salario', 'icon': 'work', 'color': '#4CAF50'},
        {'name': 'Freelance', 'icon': 'laptop', 'color': '#00BCD4'},
        {'name': 'Inversiones', 'icon': 'trending_up', 'color': '#FF9800'},
        {'name': 'Otros ingresos', 'icon': 'attach_money', 'color': '#8BC34A'},
      ];

      for (final cat in defaultExpenseCategories) {
        final docRef = _categoriesRef(userId).doc();
        final category = CategoryModel(
          id: docRef.id,
          userId: userId,
          name: cat['name']!,
          icon: cat['icon']!,
          color: cat['color']!,
          isDefault: true,
          type: TransactionType.expense,
        );
        batch.set(docRef, category.toMap());
      }

      for (final cat in defaultIncomeCategories) {
        final docRef = _categoriesRef(userId).doc();
        final category = CategoryModel(
          id: docRef.id,
          userId: userId,
          name: cat['name']!,
          icon: cat['icon']!,
          color: cat['color']!,
          isDefault: true,
          type: TransactionType.income,
        );
        batch.set(docRef, category.toMap());
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Exception(
          'Error al inicializar categorias predeterminadas: ${e.message}');
    } catch (e) {
      throw Exception(
          'Error al inicializar categorias predeterminadas: $e');
    }
  }
}
