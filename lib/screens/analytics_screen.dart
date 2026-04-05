import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../models/transaction.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<TransactionProvider>(
          builder: (ctx, provider, _) {
            final categoryData = provider.categoryBreakdown;
            final total = categoryData.values.fold(0.0, (a, b) => a + b);
            final monthlyData = provider.last6MonthsExpenses;
            final maxY = monthlyData.isEmpty
                ? 10000.0
                : (monthlyData.reduce((a, b) => a > b ? a : b) * 1.3);

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Text('Analytics', style: AppTypography.headlineSm),
                  ).animate().fadeIn(),
                ),

                // Summary Cards
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            label: 'This Month',
                            amount: provider.monthlyExpenses,
                            type: 'Expenses',
                            color: AppColors.catLoans,
                            icon: '📉',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryCard(
                            label: 'This Month',
                            amount: provider.monthlyIncome,
                            type: 'Income',
                            color: AppColors.primary,
                            icon: '📈',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Bar Chart: Spending Trend
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Spending Trend', style: AppTypography.titleMd),
                          Text('Last 6 months', style: AppTypography.labelMd),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 160,
                            child: BarChart(
                              BarChartData(
                                barGroups: monthlyData.asMap().entries.map((e) {
                                  return BarChartGroupData(
                                    x: e.key,
                                    barRods: [
                                      BarChartRodData(
                                        toY: e.value,
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            AppColors.primary.withValues(alpha: 0.5),
                                            AppColors.primary,
                                          ],
                                        ),
                                        width: 24,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ],
                                  );
                                }).toList(),
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(show: false),
                                titlesData: FlTitlesData(
                                  leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false)),
                                  topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false)),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (v, _) {
                                        const months = ['Nov', 'Dec', 'Jan', 'Feb', 'Mar', 'Apr'];
                                        final i = v.toInt();
                                        if (i < 0 || i >= months.length) {
                                          return const SizedBox();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 6),
                                          child: Text(months[i], style: AppTypography.labelSm),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                maxY: maxY,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: 200.ms).fadeIn(duration: 500.ms),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Donut Chart: Category Breakdown
                if (total > 0)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Category Breakdown', style: AppTypography.titleMd),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 220,
                              child: PieChart(
                                PieChartData(
                                  sectionsSpace: 4,
                                  centerSpaceRadius: 60,
                                  pieTouchData: PieTouchData(
                                    touchCallback: (FlTouchEvent event, PieTouchResponse? response) {
                                      setState(() {
                                        _touchedIndex = response
                                                ?.touchedSection
                                                ?.touchedSectionIndex ??
                                            -1;
                                      });
                                    },
                                  ),
                                  sections: categoryData.entries.toList().asMap().entries.map((e) {
                                    final isSelected = e.key == _touchedIndex;
                                    final cat = e.value.key;
                                    final amt = e.value.value;
                                    return PieChartSectionData(
                                      value: amt,
                                      color: cat.color,
                                      radius: isSelected ? 55 : 48,
                                      title: isSelected
                                          ? '${(amt / total * 100).toStringAsFixed(0)}%'
                                          : '',
                                      titleStyle: AppTypography.labelMd.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Legend
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: categoryData.entries.map((e) {
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: e.key.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(e.key.label, style: AppTypography.labelSm),
                                  ],
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ).animate(delay: 400.ms).fadeIn(duration: 500.ms),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final String type;
  final Color color;
  final String icon;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.type,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(type, style: AppTypography.labelMd.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(
            Formatters.currency(amount),
            style: AppTypography.titleMd.copyWith(color: AppColors.onSurface),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }
}
