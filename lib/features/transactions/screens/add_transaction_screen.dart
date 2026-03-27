import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/category_model.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/budget_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  /// When non-null the screen operates in **edit mode**.
  final TransactionModel? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  late TransactionType _selectedType;
  CategoryModel? _selectedCategory;
  late DateTime _selectedDate;
  bool _isSaving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      final tx = widget.transaction!;
      _selectedType = tx.type;
      _amountController.text = tx.amount.toStringAsFixed(2);
      _descriptionController.text = tx.description;
      _selectedDate = tx.date;
    } else {
      _selectedType = TransactionType.expense;
      _selectedDate = DateTime.now();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Pre-select category when editing
    if (_isEditing && _selectedCategory == null) {
      final categories =
          Provider.of<CategoryProvider>(context, listen: false).categories;
      final match = categories
          .where((c) => c.id == widget.transaction!.categoryId)
          .toList();
      if (match.isNotEmpty) {
        _selectedCategory = match.first;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Save / Update
  // ---------------------------------------------------------------------------

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      _showSnackBar('Selecciona una categoria');
      return;
    }

    setState(() => _isSaving = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final txProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final budgetProvider =
        Provider.of<BudgetProvider>(context, listen: false);
    final userId = authProvider.userId;

    if (userId == null) {
      _showSnackBar('No se pudo identificar al usuario');
      setState(() => _isSaving = false);
      return;
    }

    final amount = double.tryParse(
          _amountController.text.replaceAll(',', '.'),
        ) ??
        0.0;

    try {
      if (_isEditing) {
        final updated = widget.transaction!.copyWith(
          amount: amount,
          type: _selectedType,
          categoryId: _selectedCategory!.id,
          categoryName: _selectedCategory!.name,
          description: _descriptionController.text.trim(),
          date: _selectedDate,
        );
        await txProvider.updateTransaction(updated);
      } else {
        final newTx = TransactionModel(
          id: '', // Firestore will assign the ID
          userId: userId,
          amount: amount,
          type: _selectedType,
          categoryId: _selectedCategory!.id,
          categoryName: _selectedCategory!.name,
          description: _descriptionController.text.trim(),
          date: _selectedDate,
          createdAt: DateTime.now(),
        );
        await txProvider.addTransaction(newTx);
      }

      // Update related budget spent amount
      await _updateBudgetSpent(budgetProvider, userId);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error al guardar: $e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _updateBudgetSpent(
    BudgetProvider budgetProvider,
    String userId,
  ) async {
    if (_selectedType != TransactionType.expense) return;

    final budgets = budgetProvider.budgets;
    final matching = budgets
        .where(
          (b) =>
              b.categoryId == _selectedCategory!.id &&
              b.month == _selectedDate.month &&
              b.year == _selectedDate.year,
        )
        .toList();

    if (matching.isEmpty) return;

    // Re-calculate spent from all transactions
    final txProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final allTx = txProvider.transactions;

    for (final budget in matching) {
      final spent = allTx
          .where(
            (t) =>
                t.type == TransactionType.expense &&
                t.categoryId == budget.categoryId &&
                t.date.month == budget.month &&
                t.date.year == budget.year,
          )
          .fold(0.0, (sum, t) => sum + t.amount);

      await budgetProvider.updateBudget(budget.copyWith(spent: spent));
    }
  }

  // ---------------------------------------------------------------------------
  // Date picker
  // ---------------------------------------------------------------------------

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('es', 'MX'),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar transaccion' : 'Nueva transaccion'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingM,
              vertical: AppConstants.paddingL,
            ),
            children: [
              // ── Type toggle ──
              _buildTypeToggle(theme, colorScheme),
              const SizedBox(height: 32),

              // ── Amount input ──
              _buildAmountInput(theme, colorScheme),
              const SizedBox(height: 32),

              // ── Category selector ──
              Text(
                'Categoria',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 12),
              _buildCategoryGrid(theme, colorScheme),
              const SizedBox(height: 24),

              // ── Date picker ──
              _buildDatePicker(theme, colorScheme),
              const SizedBox(height: 20),

              // ── Description ──
              TextFormField(
                controller: _descriptionController,
                maxLength: AppConstants.maxDescriptionLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripcion (opcional)',
                  hintText: 'Ej: Supermercado semanal',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 32),

              // ── Save button ──
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(_isEditing ? 'Actualizar' : 'Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-widgets
  // ---------------------------------------------------------------------------

  Widget _buildTypeToggle(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: SegmentedButton<TransactionType>(
        segments: const [
          ButtonSegment(
            value: TransactionType.income,
            label: Text('Ingreso'),
            icon: Icon(Icons.arrow_downward),
          ),
          ButtonSegment(
            value: TransactionType.expense,
            label: Text('Gasto'),
            icon: Icon(Icons.arrow_upward),
          ),
        ],
        selected: {_selectedType},
        onSelectionChanged: (selection) {
          setState(() {
            _selectedType = selection.first;
            _selectedCategory = null; // reset since categories differ by type
          });
        },
        style: ButtonStyle(
          visualDensity: VisualDensity.comfortable,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      children: [
        Text(
          _selectedType == TransactionType.income ? 'Ingreso' : 'Gasto',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                AppConstants.defaultCurrencySymbol,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 4),
            IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 100, maxWidth: 260),
                child: TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa un monto';
                    }
                    final parsed =
                        double.tryParse(value.replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Monto invalido';
                    }
                    if (parsed > AppConstants.maxTransactionAmount) {
                      return 'El monto excede el limite';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(ThemeData theme, ColorScheme colorScheme) {
    return Consumer<CategoryProvider>(
      builder: (context, catProvider, _) {
        final categories = _selectedType == TransactionType.expense
            ? catProvider.expenseCategories
            : catProvider.incomeCategories;

        if (catProvider.isLoading && categories.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (categories.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No hay categorias disponibles',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            final cat = categories[index];
            final isSelected = _selectedCategory?.id == cat.id;
            final catColor = Color(int.tryParse(cat.color) ?? 0xFF78909C);
            final iconData =
                AppConstants.categoryIcons[cat.icon] ?? Icons.category;

            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: AppConstants.shortAnimation,
                decoration: BoxDecoration(
                  color: isSelected
                      ? catColor.withValues(alpha: 0.15)
                      : colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                  borderRadius:
                      BorderRadius.circular(AppConstants.radiusM),
                  border: Border.all(
                    color: isSelected ? catColor : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(iconData, color: catColor, size: 20),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cat.name,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isSelected
                            ? catColor
                            : colorScheme.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDatePicker(ThemeData theme, ColorScheme colorScheme) {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(AppConstants.radiusM),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Fecha',
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              Formatters.dateFull(_selectedDate),
              style: theme.textTheme.bodyMedium,
            ),
            Icon(
              Icons.arrow_drop_down,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
