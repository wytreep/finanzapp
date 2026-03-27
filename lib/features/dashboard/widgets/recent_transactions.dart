import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction_model.dart';

class RecentTransactions extends StatelessWidget {
  final List<TransactionModel> transactions;
  final VoidCallback? onViewAll;
  final ValueChanged<TransactionModel>? onTransactionTap;

  const RecentTransactions({
    super.key,
    required this.transactions,
    this.onViewAll,
    this.onTransactionTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recent = transactions.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transacciones Recientes',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (onViewAll != null)
                GestureDetector(
                  onTap: onViewAll,
                  child: Text(
                    'Ver todas',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Transaction list
        if (recent.isEmpty)
          _EmptyState(theme: theme)
        else
          ...recent.map((transaction) => _TransactionItem(
                transaction: transaction,
                onTap: onTransactionTap != null
                    ? () => onTransactionTap!(transaction)
                    : null,
              )),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Empty state
// -----------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  final ThemeData theme;

  const _EmptyState({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 12),
            Text(
              'Sin transacciones recientes',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Transaction item
// -----------------------------------------------------------------------------

class _TransactionItem extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;

  const _TransactionItem({
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isIncome = transaction.type == TransactionType.income;
    final amountColor = isIncome
        ? const Color(0xFF43A047)
        : const Color(0xFFE53935);
    final amountPrefix = isIncome ? '+' : '-';

    final iconData = AppConstants.categoryIcons[_iconKeyFromCategory()] ??
        Icons.category_outlined;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: amountColor.withValues(alpha: isDark ? 0.15 : 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                iconData,
                color: amountColor,
                size: 22,
              ),
            ),

            const SizedBox(width: 14),

            // Name and description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.categoryName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    transaction.description.isNotEmpty
                        ? transaction.description
                        : Formatters.dateRelative(transaction.date),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Amount and date
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$amountPrefix${Formatters.currency(transaction.amount)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: amountColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  Formatters.dateRelative(transaction.date),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Attempts to derive the icon key from the category name so the correct
  /// icon is shown even without an explicit icon field on TransactionModel.
  String _iconKeyFromCategory() {
    final map = <String, String>{
      'alimentacion': 'restaurant',
      'transporte': 'directions_car',
      'vivienda': 'home',
      'servicios': 'receipt_long',
      'salud': 'local_hospital',
      'educacion': 'school',
      'entretenimiento': 'movie',
      'ropa': 'checkroom',
      'tecnologia': 'devices',
      'mascotas': 'pets',
      'regalos': 'card_giftcard',
      'otros gastos': 'more_horiz',
      'salario': 'work',
      'freelance': 'laptop',
      'inversiones': 'trending_up',
      'ventas': 'storefront',
      'reembolso': 'replay',
      'otros ingresos': 'more_horiz',
    };

    return map[transaction.categoryName.toLowerCase()] ?? 'category';
  }
}
