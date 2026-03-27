class BudgetModel {
  final String id;
  final String userId;
  final String categoryId;
  final String categoryName;
  final double limit;
  final double spent;
  final int month;
  final int year;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.categoryName,
    required this.limit,
    this.spent = 0.0,
    required this.month,
    required this.year,
  });

  double get percentUsed => limit > 0 ? (spent / limit) * 100 : 0.0;

  bool get isOverBudget => spent > limit;

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      categoryId: map['categoryId'] as String,
      categoryName: map['categoryName'] as String,
      limit: (map['limit'] as num).toDouble(),
      spent: (map['spent'] as num?)?.toDouble() ?? 0.0,
      month: map['month'] as int,
      year: map['year'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'limit': limit,
      'spent': spent,
      'month': month,
      'year': year,
    };
  }

  BudgetModel copyWith({
    String? id,
    String? userId,
    String? categoryId,
    String? categoryName,
    double? limit,
    double? spent,
    int? month,
    int? year,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      limit: limit ?? this.limit,
      spent: spent ?? this.spent,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}
