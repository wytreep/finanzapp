import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction_model.dart';

enum ChartViewMode { weekly, monthly }

class ChartSection extends StatefulWidget {
  final List<TransactionModel> transactions;

  const ChartSection({super.key, required this.transactions});

  @override
  State<ChartSection> createState() => _ChartSectionState();
}

class _ChartSectionState extends State<ChartSection>
    with SingleTickerProviderStateMixin {
  ChartViewMode _viewMode = ChartViewMode.weekly;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleView(ChartViewMode mode) {
    if (_viewMode == mode) return;
    setState(() => _viewMode = mode);
    _animationController.reset();
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2D3A) : const Color(0xFFE8EAF0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Resumen de Gastos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              _ViewToggle(
                currentMode: _viewMode,
                onChanged: _toggleView,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Chart
          SizedBox(
            height: 200,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                final data = _viewMode == ChartViewMode.weekly
                    ? _buildWeeklyData()
                    : _buildMonthlyData();
                return BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: _calculateMaxY(data),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        tooltipRoundedRadius: 8,
                        tooltipPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            Formatters.currency(rod.toY),
                            TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 50,
                          getTitlesWidget: (value, meta) {
                            if (value == 0) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                Formatters.currencyCompact(value),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) {
                            final labels = _viewMode == ChartViewMode.weekly
                                ? _weekLabels()
                                : _monthLabels();
                            final index = value.toInt();
                            if (index < 0 || index >= labels.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                labels[index],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: _calculateInterval(data),
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.black.withValues(alpha: 0.06),
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: data.asMap().entries.map((entry) {
                      return BarChartGroupData(
                        x: entry.key,
                        barRods: [
                          BarChartRodData(
                            toY: entry.value * _animation.value,
                            width: _viewMode == ChartViewMode.weekly ? 28 : 14,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                AppTheme.primaryColor.withValues(alpha: 0.7),
                                AppTheme.primaryColor,
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                  swapAnimationDuration: const Duration(milliseconds: 400),
                  swapAnimationCurve: Curves.easeInOutCubic,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Data helpers
  // ---------------------------------------------------------------------------

  List<double> _buildWeeklyData() {
    final now = DateTime.now();
    final expenses = widget.transactions
        .where((t) => t.type == TransactionType.expense)
        .toList();

    // Group by day of the current week (Mon=0 .. Sun=6)
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final data = List.filled(7, 0.0);

    for (final t in expenses) {
      final daysDiff = t.date.difference(weekStart).inDays;
      if (daysDiff >= 0 && daysDiff < 7) {
        data[daysDiff] += t.amount;
      }
    }
    return data;
  }

  List<double> _buildMonthlyData() {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final expenses = widget.transactions
        .where((t) => t.type == TransactionType.expense)
        .toList();

    // Group into 4 weeks
    final data = List.filled(4, 0.0);
    for (final t in expenses) {
      if (t.date.month == now.month && t.date.year == now.year) {
        final weekIndex = ((t.date.day - 1) / (daysInMonth / 4)).floor();
        final safeIndex = weekIndex.clamp(0, 3);
        data[safeIndex] += t.amount;
      }
    }
    return data;
  }

  List<String> _weekLabels() =>
      const ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  List<String> _monthLabels() =>
      const ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4'];

  double _calculateMaxY(List<double> data) {
    final maxVal = data.fold(0.0, (a, b) => a > b ? a : b);
    return maxVal == 0 ? 100 : maxVal * 1.2;
  }

  double _calculateInterval(List<double> data) {
    final maxY = _calculateMaxY(data);
    if (maxY <= 0) return 25;
    return (maxY / 4).ceilToDouble();
  }
}

// -----------------------------------------------------------------------------
// Toggle widget
// -----------------------------------------------------------------------------

class _ViewToggle extends StatelessWidget {
  final ChartViewMode currentMode;
  final ValueChanged<ChartViewMode> onChanged;

  const _ViewToggle({required this.currentMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252836) : const Color(0xFFF0F2F5),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleChip(
            label: 'Semanal',
            isSelected: currentMode == ChartViewMode.weekly,
            onTap: () => onChanged(ChartViewMode.weekly),
          ),
          _ToggleChip(
            label: 'Mensual',
            isSelected: currentMode == ChartViewMode.monthly,
            onTap: () => onChanged(ChartViewMode.monthly),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
