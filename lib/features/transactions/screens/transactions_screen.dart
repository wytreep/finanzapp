import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  late DateTime _rangeStart;
  late DateTime _rangeEnd;
  String _searchQuery = '';

  // Tab indices: 0 = Todos, 1 = Ingresos, 2 = Gastos
  static const _tabLabels = ['Todos', 'Ingresos', 'Gastos'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });

    // Default to current month
    final now = DateTime.now();
    _rangeStart = DateTime(now.year, now.month);
    _rangeEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Filtering
  // ---------------------------------------------------------------------------

  List<TransactionModel> _applyFilters(List<TransactionModel> all) {
    var result = all.where((t) {
      return !t.date.isBefore(_rangeStart) && !t.date.isAfter(_rangeEnd);
    }).toList();

    // Type filter
    switch (_tabController.index) {
      case 1:
        result =
            result.where((t) => t.type == TransactionType.income).toList();
        break;
      case 2:
        result =
            result.where((t) => t.type == TransactionType.expense).toList();
        break;
    }

    // Search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((t) {
        return t.categoryName.toLowerCase().contains(query) ||
            t.description.toLowerCase().contains(query);
      }).toList();
    }

    // Sort descending by date
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  /// Groups transactions by their date (day precision) and returns an ordered
  /// list of (header, transactions) pairs.
  List<MapEntry<String, List<TransactionModel>>> _groupByDate(
    List<TransactionModel> transactions,
  ) {
    final grouped = <String, List<TransactionModel>>{};
    for (final t in transactions) {
      final key = Formatters.dateRelative(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }
    return grouped.entries.toList();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: DateTimeRange(start: _rangeStart, end: _rangeEnd),
      locale: const Locale('es', 'MX'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _rangeStart = picked.start;
        _rangeEnd = DateTime(
          picked.end.year,
          picked.end.month,
          picked.end.day,
          23,
          59,
          59,
        );
      });
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TransactionModel transaction,
  ) async {
    final provider =
        Provider.of<TransactionProvider>(context, listen: false);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar transaccion'),
        content: Text(
          'Se eliminara "${transaction.categoryName}" por '
          '${Formatters.currency(transaction.amount)}. '
          'Esta accion no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await provider.deleteTransaction(transaction.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaccion eliminada')),
        );
      }
    }
  }

  void _openAddTransaction() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTransactionScreen(),
      ),
    );
  }

  void _openEditTransaction(TransactionModel transaction) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(transaction: transaction),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.userId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacciones'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(108),
          child: Column(
            children: [
              // ── Filter tabs ──
              TabBar(
                controller: _tabController,
                labelColor: colorScheme.primary,
                unselectedLabelColor: colorScheme.onSurfaceVariant,
                indicatorColor: colorScheme.primary,
                indicatorSize: TabBarIndicatorSize.label,
                tabs: _tabLabels
                    .map((label) => Tab(text: label))
                    .toList(),
              ),
              // ── Search + date range row ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) =>
                              setState(() => _searchQuery = value),
                          style: theme.textTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Buscar transaccion...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon:
                                        const Icon(Icons.close, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 0),
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        _dateRangeLabel(),
                        style: theme.textTheme.labelMedium,
                      ),
                      onPressed: _pickDateRange,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: userId == null
          ? _buildEmptyState(context, 'Inicia sesion para ver tus transacciones')
          : Consumer<TransactionProvider>(
              builder: (context, txProvider, _) {
                if (txProvider.isLoading && txProvider.transactions.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (txProvider.error != null &&
                    txProvider.transactions.isEmpty) {
                  return _buildErrorState(context, txProvider.error!);
                }

                final filtered = _applyFilters(txProvider.transactions);

                if (filtered.isEmpty) {
                  return _buildEmptyState(
                    context,
                    _searchQuery.isNotEmpty
                        ? 'No se encontraron resultados para "$_searchQuery"'
                        : 'No hay transacciones en este periodo',
                  );
                }

                final groups = _groupByDate(filtered);

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final entry = groups[index];
                    return _buildDateGroup(context, entry.key, entry.value);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTransaction,
        tooltip: 'Agregar transaccion',
        child: const Icon(Icons.add),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-widgets
  // ---------------------------------------------------------------------------

  Widget _buildDateGroup(
    BuildContext context,
    String header,
    List<TransactionModel> transactions,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            header,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        ...transactions.map(
          (t) => TransactionTile(
            transaction: t,
            onTap: () => _openEditTransaction(t),
            confirmDismiss: (_) async {
              await _confirmDelete(context, t);
              // We handle deletion inside _confirmDelete; returning false
              // prevents the Dismissible from removing the widget itself --
              // the stream will update the list automatically.
              return false;
            },
          ),
        ),
        const Divider(indent: 16, endIndent: 16),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 72,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (message.contains('No hay transacciones'))
              ElevatedButton.icon(
                onPressed: _openAddTransaction,
                icon: const Icon(Icons.add),
                label: const Text('Agregar transaccion'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Error al cargar transacciones',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _dateRangeLabel() {
    final sameMonth = _rangeStart.month == _rangeEnd.month &&
        _rangeStart.year == _rangeEnd.year;
    if (sameMonth) {
      return Formatters.monthYear(_rangeStart);
    }
    return '${Formatters.dateDayMonth(_rangeStart)} - ${Formatters.dateDayMonth(_rangeEnd)}';
  }
}
