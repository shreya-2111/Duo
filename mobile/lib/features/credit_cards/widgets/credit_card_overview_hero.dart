import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class CreditCardOverviewHero extends StatelessWidget {
  final double totalLimit;
  final double totalSpent;
  final double availableLimit;
  final double utilizationPercent;

  const CreditCardOverviewHero({
    super.key,
    required this.totalLimit,
    required this.totalSpent,
    required this.availableLimit,
    required this.utilizationPercent,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasLimit = totalLimit > 0;
    final double progressTarget =
        hasLimit ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;
    final bool isHigh = hasLimit && utilizationPercent >= 80;
    final bool isModerate =
        hasLimit && utilizationPercent >= 50 && utilizationPercent < 80;

    final Color barColor = isHigh
        ? DuoColors.expenseRed
        : (isModerate ? DuoColors.gold : DuoColors.sageSurface);
    final String statusLabel = !hasLimit
        ? 'No Cards'
        : (isHigh
            ? 'High Usage'
            : (isModerate ? 'Moderate' : 'Healthy'));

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
                'Available Credit Limit',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 13,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: DuoTypography.secondaryLabelMedium.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            DuoFormatters.formatCurrency(availableLimit),
            style: DuoTypography.financialDisplay.copyWith(
              fontFamily: DuoTypography.displayFont,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progressTarget),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MetricColumn(
                  label: 'Total Limit',
                  value: DuoFormatters.formatCurrency(totalLimit),
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Total Spent',
                  value: DuoFormatters.formatCurrency(totalSpent),
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Utilization',
                  value: hasLimit
                      ? '${utilizationPercent.toStringAsFixed(0)}%'
                      : '0%',
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _MetricColumn({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: DuoTypography.secondaryLabel.copyWith(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 11.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: DuoTypography.bodyMedium.copyWith(
            fontFamily: DuoTypography.displayFont,
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
