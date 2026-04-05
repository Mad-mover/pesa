import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../widgets/transaction_tile.dart';
import '../utils/formatters.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _query = '';
  TransactionType? _filterType;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildFilters(),
            Expanded(
              child: Consumer<TransactionProvider>(
                builder: (ctx, provider, _) {
                  final txs = provider.filter(
                    type: _filterType,
                    query: _query.isEmpty ? null : _query,
                  );

                  if (txs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('🔍', style: const TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text('No transactions found',
                              style: AppTypography.headlineSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              )),
                        ],
                      ),
                    );
                  }

                  // Group by date
                  final grouped = <String, List<Transaction>>{};
                  for (final tx in txs) {
                    final key = Formatters.relativeDate(tx.date);
                    grouped.putIfAbsent(key, () => []).add(tx);
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: grouped.length,
                    itemBuilder: (ctx, groupIdx) {
                      final dateLabel = grouped.keys.elementAt(groupIdx);
                      final group = grouped[dateLabel]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                            child: Text(dateLabel, style: AppTypography.labelLg),
                          ).animate().fadeIn(),
                          ...group.asMap().entries.map((e) => TransactionTile(
                                transaction: e.value,
                                index: e.key,
                              )),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Transactions', style: AppTypography.headlineSm),
          const SizedBox(height: 14),
          // Search Bar
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: AppTypography.bodyMd,
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                hintStyle: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.onSurfaceVariant, size: 20),
                border: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildFilters() {
    final filters = [
      ('All', null),
      ('Income', TransactionType.income),
      ('Expenses', TransactionType.expense),
      ('Transfer', TransactionType.transfer),
    ];

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: filters.length,
        itemBuilder: (ctx, i) {
          final (label, type) = filters[i];
          final isSelected = _filterType == type;
          return GestureDetector(
            onTap: () => setState(() => _filterType = type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                label,
                style: AppTypography.labelMd.copyWith(
                  color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms);
  }
}
