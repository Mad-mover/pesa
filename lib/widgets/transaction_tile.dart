import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/transaction.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/formatters.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final int index;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final amountColor = isIncome ? AppColors.primary : AppColors.catLoans;
    final prefix = isIncome ? '+' : '-';
    final catColor = transaction.category.color;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: Row(
          children: [
            // Category Icon
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  transaction.category.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Description + Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: AppTypography.titleSm,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (transaction.mpesaRef != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.catMpesa.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            transaction.mpesaRef!,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.catMpesa,
                              fontFamily: 'monospace',
                              fontSize: 9,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        Formatters.relativeDate(transaction.date),
                        style: AppTypography.labelSm,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '· ${Formatters.time(transaction.date)}',
                        style: AppTypography.labelSm,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$prefix KSh ${Formatters.compact(transaction.amount)}',
                  style: AppTypography.currencyMd.copyWith(color: amountColor),
                ),
                if (transaction.balanceAfter != null)
                  Text(
                    'Bal: ${Formatters.compact(transaction.balanceAfter!)}',
                    style: AppTypography.labelSm,
                  ),
              ],
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: index * 50))
        .fadeIn(duration: 400.ms)
        .slideX(begin: 0.05, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }
}
