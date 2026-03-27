import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Future<bool> Function(DismissDirection)? confirmDismiss;
  final DismissDirectionCallback? onDismissed;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onLongPress,
    this.confirmDismiss,
    this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isIncome = transaction.type == TransactionType.income;
    final amountColor = isIncome
        ? const Color(0xFF43A047) // successColor
        : const Color(0xFFE53935); // errorColor
    final amountPrefix = isIncome ? '+' : '-';
    final formattedAmount =
        '$amountPrefix${Formatters.currency(transaction.amount)}';

    // Resolve category icon and color
    final iconData = AppConstants.categoryIcons[_iconKeyFromName()] ??
        Icons.category_outlined;
    final categoryColor = _resolveCategoryColor();

    final tile = ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: categoryColor.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(
          iconData,
          color: categoryColor,
          size: 22,
        ),
      ),
      title: Text(
        transaction.categoryName,
        style: theme.textTheme.titleMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        _buildSubtitle(),
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        formattedAmount,
        style: theme.textTheme.titleMedium?.copyWith(
          color: amountColor,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );

    if (confirmDismiss != null || onDismissed != null) {
      return Dismissible(
        key: ValueKey(transaction.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: confirmDismiss,
        onDismissed: onDismissed,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: colorScheme.error.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          child: Icon(
            Icons.delete_outline,
            color: colorScheme.error,
          ),
        ),
        child: tile,
      );
    }

    return tile;
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String _buildSubtitle() {
    final date = Formatters.dateRelative(transaction.date);
    if (transaction.description.isNotEmpty) {
      return '${transaction.description}  \u2022  $date';
    }
    return date;
  }

  /// Attempts to map the category name to an icon key defined in AppConstants.
  String _iconKeyFromName() {
    final mapping = <String, String>{
      'Alimentacion': 'restaurant',
      'Transporte': 'directions_car',
      'Vivienda': 'home',
      'Servicios': 'receipt_long',
      'Salud': 'local_hospital',
      'Educacion': 'school',
      'Entretenimiento': 'movie',
      'Ropa': 'checkroom',
      'Tecnologia': 'devices',
      'Mascotas': 'pets',
      'Regalos': 'card_giftcard',
      'Otros gastos': 'more_horiz',
      'Salario': 'work',
      'Freelance': 'laptop',
      'Inversiones': 'trending_up',
      'Ventas': 'storefront',
      'Reembolso': 'replay',
      'Otros ingresos': 'more_horiz',
    };
    return mapping[transaction.categoryName] ?? 'more_horiz';
  }

  /// Best-effort color resolution from the default category list.
  Color _resolveCategoryColor() {
    for (final cat in AppConstants.defaultExpenseCategories) {
      if (cat['name'] == transaction.categoryName) {
        return Color(cat['color'] as int);
      }
    }
    for (final cat in AppConstants.defaultIncomeCategories) {
      if (cat['name'] == transaction.categoryName) {
        return Color(cat['color'] as int);
      }
    }
    return const Color(0xFF78909C);
  }
}
