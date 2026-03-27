import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/budget_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../models/budget_model.dart';
import '../../../models/category_model.dart';
import '../../../models/transaction_model.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/category_icon.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late int _selectedMonth;
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;
  }

  static const List<String> _monthNames = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
  ];

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth += delta;
      if (_selectedMonth > 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else if (_selectedMonth < 1) {
        _selectedMonth = 12;
        _selectedYear--;
      }
    });
    _loadBudgets();
  }

  void _loadBudgets() {
    final userId = context.read<AuthProvider>().currentUser?.uid;
    if (userId != null) {
      context.read<BudgetProvider>().loadBudgets(userId, _selectedMonth, _selectedYear);
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetProvider = context.watch<BudgetProvider>();
    final categoryProvider = context.watch<CategoryProvider>();
    final theme = Theme.of(context);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Presupuesto',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => _showAddBudgetDialog(categoryProvider.expenseCategories),
                  icon: Icon(Icons.add_circle_outline, color: theme.colorScheme.primary),
                ),
              ],
            ),
          ),

          // Month Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                    iconSize: 28,
                  ),
                  Text(
                    '${_monthNames[_selectedMonth - 1]} $_selectedYear',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right),
                    iconSize: 28,
                  ),
                ],
              ),
            ),
          ),

          // Budget List
          Expanded(
            child: budgetProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : budgetProvider.budgets.isEmpty
                    ? EmptyState(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'Sin presupuestos',
                        subtitle: 'Define un presupuesto mensual por categoría para controlar tus gastos.',
                        actionLabel: 'Agregar presupuesto',
                        onAction: () => _showAddBudgetDialog(categoryProvider.expenseCategories),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        itemCount: budgetProvider.budgets.length,
                        itemBuilder: (context, index) {
                          return _buildBudgetCard(budgetProvider.budgets[index], theme);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BudgetModel budget, ThemeData theme) {
    final percent = budget.percentUsed;
    final progressColor = percent < 75
        ? Colors.green
        : percent < 90
            ? Colors.orange
            : Colors.red;
    final remaining = budget.limit - budget.spent;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CategoryIcon(categoryName: budget.categoryName, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.categoryName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        remaining >= 0
                            ? 'Disponible: ${Formatters.formatCurrency(remaining)}'
                            : 'Excedido: ${Formatters.formatCurrency(remaining.abs())}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: remaining >= 0 ? Colors.grey : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.formatCurrency(budget.spent),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'de ${Formatters.formatCurrency(budget.limit)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (percent / 100).clamp(0.0, 1.0),
                backgroundColor: progressColor.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation(progressColor),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${percent.toStringAsFixed(0)}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: progressColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddBudgetDialog(List<CategoryModel> categories) {
    String? selectedCategoryId;
    String? selectedCategoryName;
    final limitController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nuevo Presupuesto'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: categories.map((cat) {
                  return DropdownMenuItem(
                    value: cat.id,
                    child: Text(cat.name),
                  );
                }).toList(),
                onChanged: (val) {
                  setDialogState(() {
                    selectedCategoryId = val;
                    selectedCategoryName = categories
                        .firstWhere((c) => c.id == val)
                        .name;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: limitController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Límite mensual',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedCategoryId == null || limitController.text.isEmpty) return;
                final limit = double.tryParse(limitController.text);
                if (limit == null || limit <= 0) return;

                final userId = context.read<AuthProvider>().currentUser?.uid;
                if (userId == null) return;

                final budget = BudgetModel(
                  id: '',
                  userId: userId,
                  categoryId: selectedCategoryId!,
                  categoryName: selectedCategoryName!,
                  limit: limit,
                  spent: 0,
                  month: _selectedMonth,
                  year: _selectedYear,
                );

                context.read<BudgetProvider>().setBudget(budget);
                Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
