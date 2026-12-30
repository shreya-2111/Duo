import 'package:flutter/material.dart';
import '../../../core/models/expense_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class RecentTransactionsSection extends StatelessWidget {
  final List<ExpenseModel> transactions;
  final ValueChanged<ExpenseModel> onTapTransaction;
  final VoidCallback onViewAll;

  const RecentTransactionsSection({
    super.key,
    required this.transactions,
    required this.onTapTransaction,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: DuoTypography.sectionTitle.copyWith(
                fontFamily: DuoTypography.displayFont,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View All',
                style: DuoTypography.button.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  fontSize: 13,
                  color: DuoColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (transactions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: DuoColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: DuoColors.border),
              boxShadow: DuoColors.subtleShadow,
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: DuoColors.sageSurface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: DuoColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'No transactions yet',
                  style: DuoTypography.cardHeading.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap Add Expense to log your first transaction.',
                  style: DuoTypography.secondaryLabel.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: DuoColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: DuoColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: DuoColors.border),
              boxShadow: DuoColors.subtleShadow,
            ),
            child: Column(
              children: List.generate(transactions.take(5).length, (index) {
                final exp = transactions[index];
                final isLast = index == transactions.take(5).length - 1;
                final catColor = DuoFormatters.colorForCategory(exp.category);
                return Column(
                  children: [
                    InkWell(
                      onTap: () => onTapTransaction(exp),
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                DuoFormatters.iconForCategory(exp.category),
                                color: catColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exp.title,
                                    style: DuoTypography.bodyMedium.copyWith(
                                      fontFamily: DuoTypography.displayFont,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${exp.category} • ${exp.paymentMethod} • ${DuoFormatters.formatShortDate(exp.expenseDate)}',
                                    style: DuoTypography.secondaryLabel.copyWith(
                                      fontFamily: DuoTypography.displayFont,
                                      color: DuoColors.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '-${DuoFormatters.formatCurrency(exp.amount)}',
                              style: DuoTypography.financialListAmount.copyWith(
                                fontFamily: DuoTypography.displayFont,
                                color: DuoColors.expenseRed,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isLast)
                      const Divider(height: 1, indent: 68, endIndent: 16),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }
}
