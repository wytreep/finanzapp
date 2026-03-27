import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  // ───── App Info ─────
  static const String appName = 'FinanzApp';
  static const String appTagline = 'Tu control financiero inteligente';
  static const String appVersion = '1.0.0';

  // ───── Currency ─────
  static const String defaultCurrencyCode = 'MXN';
  static const String defaultCurrencySymbol = '\$';
  static const int decimalDigits = 2;

  static const Map<String, String> currencySymbols = {
    'MXN': '\$',
    'USD': 'US\$',
    'EUR': '\u20AC',
    'GBP': '\u00A3',
    'COP': 'COL\$',
    'ARS': 'AR\$',
    'CLP': 'CL\$',
    'PEN': 'S/',
    'BRL': 'R\$',
  };

  // ───── Default Expense Categories ─────
  static const List<Map<String, dynamic>> defaultExpenseCategories = [
    {'name': 'Alimentacion', 'icon': 'restaurant', 'color': 0xFFE53935},
    {'name': 'Transporte', 'icon': 'directions_car', 'color': 0xFF1E88E5},
    {'name': 'Vivienda', 'icon': 'home', 'color': 0xFF43A047},
    {'name': 'Servicios', 'icon': 'receipt_long', 'color': 0xFFFB8C00},
    {'name': 'Salud', 'icon': 'local_hospital', 'color': 0xFFE91E63},
    {'name': 'Educacion', 'icon': 'school', 'color': 0xFF8E24AA},
    {'name': 'Entretenimiento', 'icon': 'movie', 'color': 0xFFFF7043},
    {'name': 'Ropa', 'icon': 'checkroom', 'color': 0xFF5C6BC0},
    {'name': 'Tecnologia', 'icon': 'devices', 'color': 0xFF00ACC1},
    {'name': 'Mascotas', 'icon': 'pets', 'color': 0xFF8D6E63},
    {'name': 'Regalos', 'icon': 'card_giftcard', 'color': 0xFFAB47BC},
    {'name': 'Otros gastos', 'icon': 'more_horiz', 'color': 0xFF78909C},
  ];

  // ───── Default Income Categories ─────
  static const List<Map<String, dynamic>> defaultIncomeCategories = [
    {'name': 'Salario', 'icon': 'work', 'color': 0xFF43A047},
    {'name': 'Freelance', 'icon': 'laptop', 'color': 0xFF1E88E5},
    {'name': 'Inversiones', 'icon': 'trending_up', 'color': 0xFF00ACC1},
    {'name': 'Ventas', 'icon': 'storefront', 'color': 0xFFFB8C00},
    {'name': 'Reembolso', 'icon': 'replay', 'color': 0xFF8E24AA},
    {'name': 'Otros ingresos', 'icon': 'more_horiz', 'color': 0xFF78909C},
  ];

  // ───── Icon Map ─────
  static const Map<String, IconData> categoryIcons = {
    'restaurant': Icons.restaurant,
    'directions_car': Icons.directions_car,
    'home': Icons.home,
    'receipt_long': Icons.receipt_long,
    'local_hospital': Icons.local_hospital,
    'school': Icons.school,
    'movie': Icons.movie,
    'checkroom': Icons.checkroom,
    'devices': Icons.devices,
    'pets': Icons.pets,
    'card_giftcard': Icons.card_giftcard,
    'more_horiz': Icons.more_horiz,
    'work': Icons.work,
    'laptop': Icons.laptop,
    'trending_up': Icons.trending_up,
    'storefront': Icons.storefront,
    'replay': Icons.replay,
    'shopping_cart': Icons.shopping_cart,
    'flight': Icons.flight,
    'fitness_center': Icons.fitness_center,
    'savings': Icons.savings,
    'account_balance': Icons.account_balance,
    'attach_money': Icons.attach_money,
  };

  // ───── Transaction Types ─────
  static const String typeExpense = 'expense';
  static const String typeIncome = 'income';

  // ───── Date Filters ─────
  static const String filterToday = 'today';
  static const String filterWeek = 'week';
  static const String filterMonth = 'month';
  static const String filterYear = 'year';
  static const String filterCustom = 'custom';

  // ───── Limits ─────
  static const int maxDescriptionLength = 200;
  static const int maxCategoryNameLength = 30;
  static const double maxTransactionAmount = 9999999.99;
  static const int transactionsPageSize = 20;

  // ───── Animation Durations ─────
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);

  // ───── Padding ─────
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;

  // ───── Border Radius ─────
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
}
