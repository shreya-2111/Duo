import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class MonthlySpendingCard extends StatelessWidget {
  final double totalSpent;
  final double budgetLimit;
  final bool isFilteredRange;
  final VoidCallback onBudgetTap;

  const MonthlySpendingCard({
    super.key,
    required this.totalSpent,
    required this.budgetLimit,
    this.isFilteredRange = false,
    required this.onBudgetTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasBudget = budgetLimit > 0;
    final double percentage = hasBudget ? (totalSpent / budgetLimit * 100.0) : 0.0;
    final double progressTarget =
        hasBudget ? (totalSpent / budgetLimit).clamp(0.0, 1.0) : 0.0;
    final double remaining = hasBudget ? (budgetLimit - totalSpent) : 0.0;
    final bool isOver = hasBudget && percentage > 100;
    final bool isNearLimit = hasBudget && percentage >= 80 && percentage <= 100;

    final String statusLabel;
    final Color statusBg;
    final Color statusFg;
    final Color barColor;

    if (!hasBudget) {
      statusLabel = 'No Limit Set';
      statusBg = Colors.white.withValues(alpha: 0.14);
      statusFg = Colors.white;
      barColor = DuoColors.sageSurface;
    } else if (isOver) {
      statusLabel = 'Over Budget';
      statusBg = DuoColors.expenseRed.withValues(alpha: 0.25);
      statusFg = const Color(0xFFFFD8D5);
      barColor = DuoColors.expenseRed;
    } else if (isNearLimit) {
      statusLabel = 'Near Limit';
      statusBg = DuoColors.gold.withValues(alpha: 0.26);
      statusFg = const Color(0xFFFFECC7);
      barColor = DuoColors.gold;
    } else {
      statusLabel = 'On Track';
      statusBg = DuoColors.incomeGreen.withValues(alpha: 0.35);
      statusFg = DuoColors.sageSurface;
      barColor = DuoColors.sageSurface;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: DuoColors.deepForest,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: DuoColors.deepForest.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isFilteredRange ? 'Filtered Spending' : 'Total Spent This Month',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: onBudgetTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: DuoTypography.secondaryLabelMedium.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: statusFg,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  DuoFormatters.formatCurrency(totalSpent),
                  style: DuoTypography.financialDisplay.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onBudgetTap,
                style: TextButton.styleFrom(
                  backgroundColor: hasBudget
                      ? Colors.white.withValues(alpha: 0.16)
                      : Colors.white,
                  foregroundColor: hasBudget ? Colors.white : DuoColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: Icon(
                  hasBudget ? Icons.tune_rounded : Icons.add_rounded,
                  size: 16,
                ),
                label: Text(
                  hasBudget ? 'Edit Budget' : 'Set Budget',
                  style: DuoTypography.secondaryLabelMedium.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: hasBudget ? Colors.white : DuoColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Progress Bar
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progressTarget),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Metrics Row
          Row(
            children: [
              _SpendingMetric(
                label: 'Monthly Limit',
                value: hasBudget ? DuoFormatters.formatCurrency(budgetLimit) : 'Not Set',
              ),
              _SpendingMetric(
                label: isOver ? 'Over By' : 'Remaining',
                value: hasBudget
                    ? DuoFormatters.formatCurrency(
                        isOver ? (totalSpent - budgetLimit) : remaining.clamp(0, double.infinity),
                      )
                    : '—',
              ),
              _SpendingMetric(
                label: 'Used',
                value: hasBudget ? '${percentage.toStringAsFixed(0)}%' : '—',
                alignEnd: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpendingMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _SpendingMetric({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: DuoTypography.secondaryLabel.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: DuoTypography.financialListAmount.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
