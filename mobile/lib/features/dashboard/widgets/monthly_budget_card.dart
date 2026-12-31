import 'package:flutter/material.dart';
import '../../../core/models/budget_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class MonthlyBudgetCard extends StatelessWidget {
  final BudgetModel budget;
  final VoidCallback onTap;

  const MonthlyBudgetCard({
    super.key,
    required this.budget,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double limit = budget.amountLimit;
    final double spent = budget.totalSpent;
    final double remaining = budget.remaining;

    // Safe division-by-zero handling
    final double percentUsed = limit > 0 ? (spent / limit * 100.0) : 0.0;
    final double progressTarget = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;

    final bool isOver = limit > 0 && percentUsed > 100;
    final bool isNearLimit = limit > 0 && percentUsed >= 80 && percentUsed <= 100;
    final bool noBudgetSet = limit <= 0;

    final String statusLabel;
    final Color statusBg;
    final Color statusFg;
    final Color barColor;

    if (noBudgetSet) {
      statusLabel = 'Set Budget';
      statusBg = Colors.white.withValues(alpha: 0.14);
      statusFg = Colors.white;
      barColor = DuoColors.sageSurface;
    } else if (isOver) {
      statusLabel = 'Over Budget';
      statusBg = DuoColors.expenseRed.withValues(alpha: 0.24);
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

    final String heroLabel = noBudgetSet
        ? 'Total Spent This Month'
        : (isOver ? 'Over Monthly Budget By' : 'Remaining This Month');

    final double heroAmount = noBudgetSet
        ? spent
        : (isOver ? (spent - limit) : remaining);

    return Material(
      color: DuoColors.deepForest,
      borderRadius: BorderRadius.circular(22),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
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
              // Top row: label + status pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    heroLabel,
                    style: DuoTypography.secondaryLabelMedium.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 13,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: noBudgetSet ? 12 : 10,
                      vertical: noBudgetSet ? 6 : 4,
                    ),
                    decoration: BoxDecoration(
                      color: noBudgetSet ? Colors.white : statusBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (noBudgetSet) ...[
                          const Icon(
                            Icons.add_rounded,
                            size: 14,
                            color: DuoColors.deepForest,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          statusLabel,
                          style: DuoTypography.secondaryLabelMedium.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            color: noBudgetSet ? DuoColors.deepForest : statusFg,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Hero Financial Value
              Text(
                DuoFormatters.formatCurrency(heroAmount),
                style: DuoTypography.financialDisplay.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 18),

              // Smooth Animated Spending Progress Bar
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
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),

              // Bottom Metrics Row
              Row(
                children: [
                  _HeroMetric(
                    label: 'Monthly Budget',
                    value: noBudgetSet ? 'Not Set' : DuoFormatters.formatCurrency(limit),
                  ),
                  _HeroMetric(
                    label: 'Total Spent',
                    value: DuoFormatters.formatCurrency(spent),
                  ),
                  _HeroMetric(
                    label: 'Used',
                    value: noBudgetSet ? '—' : '${percentUsed.toStringAsFixed(0)}%',
                    alignEnd: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _HeroMetric({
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
              color: Colors.white.withValues(alpha: 0.68),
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
