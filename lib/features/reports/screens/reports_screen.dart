import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../models/transaction_model.dart';
import '../../../services/export_service.dart';
import '../../../core/utils/formatters.dart';
import 'package:share_plus/share_plus.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTimeRange? _dateRange;
  final ExportService _exportService = ExportService();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateRange = DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: DateTime(now.year, now.month + 1, 0),
    );
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      locale: const Locale('es', 'ES'),
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
      _loadData();
    }
  }

  void _loadData() {
    final userId = context.read<AuthProvider>().currentUser?.uid;
    if (userId == null || _dateRange == null) return;
    context.read<TransactionProvider>().loadTransactions(
      userId,
      startDate: _dateRange!.start,
      endDate: _dateRange!.end,
    );
  }

  Future<void> _exportCSV() async {
    final transactions = context.read<TransactionProvider>().transactions;
    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay transacciones para exportar')),
      );
      return;
    }
    try {
      final file = await _exportService.exportToCSV(transactions);
      await Share.shareXFiles([XFile(file.path)], text: 'Reporte FinanzApp');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al exportar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = context.watch<TransactionProvider>();
    final transactions = transactionProvider.transactions;
    final theme = Theme.of(context);

    final expenses = transactions.where((t) => t.type == TransactionType.expense).toList();
    final incomes = transactions.where((t) => t.type == TransactionType.income).toList();
    final totalExpense = expenses.fold<double>(0, (sum, t) => sum + t.amount);
    final totalIncome = incomes.fold<double>(0, (sum, t) => sum + t.amount);
    final savingsRate = totalIncome > 0 ? ((totalIncome - totalExpense) / totalIncome * 100) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _exportCSV,
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Exportar CSV',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Range Selector
            InkWell(
              onTap: _selectDateRange,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    if (_dateRange != null)
                      Text(
                        '${Formatters.formatDateShort(_dateRange!.start)} - ${Formatters.formatDateShort(_dateRange!.end)}',
                        style: theme.textTheme.bodyLarge,
                      ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Summary Cards
            Row(
              children: [
                Expanded(child: _buildSummaryCard('Ingresos', totalIncome, Colors.green, theme)),
                const SizedBox(width: 12),
                Expanded(child: _buildSummaryCard('Gastos', totalExpense, Colors.red, theme)),
              ],
            ),
            const SizedBox(height: 12),
            _buildSummaryCard(
              'Tasa de ahorro',
              savingsRate,
              savingsRate >= 0 ? Colors.blue : Colors.red,
              theme,
              isPercentage: true,
            ),

            const SizedBox(height: 24),

            // Pie Chart - Expense Distribution
            if (expenses.isNotEmpty) ...[
              Text(
                'Distribución de Gastos',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: _buildPieChart(transactionProvider.expensesByCategory, theme),
              ),
              const SizedBox(height: 16),
              _buildCategoryLegend(transactionProvider.expensesByCategory, totalExpense, theme),
            ],

            const SizedBox(height: 24),

            // Income vs Expense Bar Chart
            Text(
              'Ingresos vs Gastos',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _buildComparisonChart(totalIncome, totalExpense, theme),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, double value, Color color, ThemeData theme, {bool isPercentage = false}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey)),
            const SizedBox(height: 4),
            Text(
              isPercentage ? '${value.toStringAsFixed(1)}%' : Formatters.formatCurrency(value),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static final List<Color> _chartColors = [
    const Color(0xFF1A73E8),
    const Color(0xFF00BFA5),
    const Color(0xFFFF6D00),
    const Color(0xFFD500F9),
    const Color(0xFFFF1744),
    const Color(0xFFFFD600),
    const Color(0xFF00E676),
    const Color(0xFF2979FF),
    const Color(0xFFFF9100),
    const Color(0xFF76FF03),
  ];

  Widget _buildPieChart(Map<String, double> data, ThemeData theme) {
    final entries = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final sections = entries.asMap().entries.map((entry) {
      final color = _chartColors[entry.key % _chartColors.length];
      return PieChartSectionData(
        value: entry.value.value,
        color: color,
        radius: 80,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        title: '',
      );
    }).toList();

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
      ),
    );
  }

  Widget _buildCategoryLegend(Map<String, double> data, double total, ThemeData theme) {
    final entries = data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      children: entries.asMap().entries.map((entry) {
        final color = _chartColors[entry.key % _chartColors.length];
        final percent = total > 0 ? (entry.value.value / total * 100) : 0.0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(entry.value.key, style: theme.textTheme.bodyMedium)),
              Text(
                Formatters.formatCurrency(entry.value.value),
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 45,
                child: Text(
                  '${percent.toStringAsFixed(0)}%',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildComparisonChart(double income, double expense, ThemeData theme) {
    final maxY = (income > expense ? income : expense) * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY > 0 ? maxY : 100,
        barGroups: [
          BarChartGroupData(x: 0, barRods: [
            BarChartRodData(
              toY: income,
              color: Colors.green,
              width: 40,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            ),
          ]),
          BarChartGroupData(x: 1, barRods: [
            BarChartRodData(
              toY: expense,
              color: Colors.red,
              width: 40,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            ),
          ]),
        ],
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                switch (value.toInt()) {
                  case 0:
                    return const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Ingresos', style: TextStyle(fontSize: 12)),
                    );
                  case 1:
                    return const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Gastos', style: TextStyle(fontSize: 12)),
                    );
                  default:
                    return const SizedBox.shrink();
                }
              },
            ),
          ),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
      ),
    );
  }
}
