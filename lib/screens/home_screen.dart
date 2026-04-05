import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer2<TransactionProvider, SettingsProvider>(
          builder: (ctx, txProvider, settings, _) {
            return CustomScrollView(
              slivers: [
                // ── App Bar ──────────────────────────────────────
                SliverToBoxAdapter(
                  child: _buildHeader(context, settings.userName),
                ),

                // ── Balance Card ──────────────────────────────────
                SliverToBoxAdapter(
                  child: BalanceCard(
                    balance: txProvider.totalBalance,
                    income: txProvider.monthlyIncome,
                    expenses: txProvider.monthlyExpenses,
                  ),
                ),

                // ── Quick Actions ─────────────────────────────────
                SliverToBoxAdapter(
                  child: _buildQuickActions(context),
                ),

                // ── Spending Chart ────────────────────────────────
                SliverToBoxAdapter(
                  child: _buildSpendingChart(txProvider),
                ),

                // ── Recent Transactions ───────────────────────────
                SliverToBoxAdapter(
                  child: _buildSectionHeader(
                    context,
                    'Recent Transactions',
                    onViewAll: () => context.go('/transactions'),
                  ),
                ),

                if (txProvider.recent.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptyState(),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final tx = txProvider.recent[i];
                        return TransactionTile(
                          transaction: tx,
                          index: i,
                          onTap: () {},
                        );
                      },
                      childCount: txProvider.recent.length,
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: _buildFab(context),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good morning 👋', style: AppTypography.labelLg),
              const SizedBox(height: 2),
              Text(name, style: AppTypography.headlineSm),
            ],
          ),
          GestureDetector(
            onTap: () => context.go('/settings'),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      _QuickAction(
        label: 'Add',
        icon: Icons.add_rounded,
        color: AppColors.primary,
        onTap: () => context.go('/add-transaction'),
      ),
      _QuickAction(
        label: 'SMS',
        icon: Icons.sms_rounded,
        color: AppColors.catMpesa,
        onTap: () => context.go('/paste-sms'),
      ),
      _QuickAction(
        label: 'Loans',
        icon: Icons.handshake_rounded,
        color: AppColors.catLoans,
        onTap: () => context.go('/loans'),
      ),
      _QuickAction(
        label: 'Reports',
        icon: Icons.bar_chart_rounded,
        color: AppColors.catTransport,
        onTap: () => context.go('/analytics'),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: actions
            .asMap()
            .entries
            .map(
              (e) => _QuickActionButton(action: e.value, index: e.key),
            )
            .toList(),
      ),
    );
  }

  Widget _buildSpendingChart(TransactionProvider provider) {
    final data = provider.last6MonthsExpenses;
    final maxY = data.isEmpty ? 10000.0 : (data.reduce((a, b) => a > b ? a : b) * 1.3);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Monthly Spending', style: AppTypography.titleMd),
                Text('6 months', style: AppTypography.labelMd),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 120,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final months = ['N', 'D', 'J', 'F', 'M', 'A'];
                          final idx = value.toInt();
                          if (idx < 0 || idx >= months.length) return const SizedBox();
                          return Text(
                            months[idx],
                            style: AppTypography.labelSm,
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 5,
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: data.asMap().entries.map((e) =>
                          FlSpot(e.key.toDouble(), e.value)).toList(),
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 2.5,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.primary,
                          strokeWidth: 2,
                          strokeColor: AppColors.surface,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.primary.withValues(alpha: 0.20),
                            AppColors.primary.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: 300.ms)
        .fadeIn(duration: 500.ms)
        .slideY(begin: 0.05, end: 0);
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title, {
    VoidCallback? onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.titleMd),
          if (onViewAll != null)
            GestureDetector(
              onTap: onViewAll,
              child: Text(
                'View all',
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Text('🧾', style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'No transactions yet',
              style: AppTypography.headlineSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add a transaction or paste an M-Pesa SMS',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFab(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => context.go('/add-transaction'),
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      icon: const Icon(Icons.add_rounded),
      label: Text('Add', style: AppTypography.labelLg.copyWith(color: AppColors.onPrimary)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ).animate(delay: 600.ms).scale(
      begin: const Offset(0.5, 0.5),
      end: const Offset(1, 1),
      curve: Curves.elasticOut,
      duration: 700.ms,
    );
  }
}

class _QuickAction {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class _QuickActionButton extends StatefulWidget {
  final _QuickAction action;
  final int index;

  const _QuickActionButton({required this.action, required this.index});

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.action.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: widget.action.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(widget.action.icon, color: widget.action.color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(widget.action.label, style: AppTypography.labelMd),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 200 + widget.index * 80))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOut);
  }
}
