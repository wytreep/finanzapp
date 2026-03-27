class FirebaseConstants {
  FirebaseConstants._();

  // ───── Firestore Collection Names ─────
  static const String usersCollection = 'users';
  static const String transactionsCollection = 'transactions';
  static const String categoriesCollection = 'categories';
  static const String budgetsCollection = 'budgets';
  static const String recurringCollection = 'recurring_transactions';
  static const String notificationsCollection = 'notifications';

  // ───── Firestore Sub-collection Names ─────
  static const String userTransactions = 'user_transactions';
  static const String userCategories = 'user_categories';
  static const String userBudgets = 'user_budgets';

  // ───── Firestore Field Names ─────
  static const String fieldUserId = 'userId';
  static const String fieldAmount = 'amount';
  static const String fieldType = 'type';
  static const String fieldCategory = 'category';
  static const String fieldCategoryId = 'categoryId';
  static const String fieldDescription = 'description';
  static const String fieldDate = 'date';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';
  static const String fieldName = 'name';
  static const String fieldIcon = 'icon';
  static const String fieldColor = 'color';
  static const String fieldBudgetLimit = 'budgetLimit';
  static const String fieldSpent = 'spent';
  static const String fieldMonth = 'month';
  static const String fieldYear = 'year';
  static const String fieldIsActive = 'isActive';

  // ───── Firebase Storage Paths ─────
  static const String profileImagesPath = 'profile_images';
  static const String receiptImagesPath = 'receipt_images';

  // ───── User Document Fields ─────
  static const String fieldEmail = 'email';
  static const String fieldDisplayName = 'displayName';
  static const String fieldPhotoUrl = 'photoUrl';
  static const String fieldCurrency = 'currency';
  static const String fieldJoinedAt = 'joinedAt';
  static const String fieldLastLogin = 'lastLogin';
}
