import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MoneyHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback onInsightsTap;
  final VoidCallback onAddTransactionTap;

  const MoneyHeader({
    super.key,
    this.onBack,
    required this.onInsightsTap,
    required this.onAddTransactionTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Row(
      children: [
        if (onBack != null || Navigator.canPop(context)) ...[
          Material(
            color: p.surface,
            shape: CircleBorder(
              side: BorderSide(color: p.divider.withValues(alpha: 0.9)),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: p.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            'Money',
            style: DuoTypography.pageTitle.copyWith(
              fontFamily: DuoTypography.displayFont,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ),
        // Optional Insights Shortcut
        Material(
          color: p.surface,
          shape: CircleBorder(
            side: BorderSide(color: p.divider.withValues(alpha: 0.9)),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onInsightsTap,
            child: Tooltip(
              message: 'Spending Insights',
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: p.primary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Add Transaction Button
        ElevatedButton.icon(
          onPressed: onAddTransactionTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: p.primary,
            foregroundColor: p.isDark ? p.background : Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(
            'Add',
            style: DuoTypography.button.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.isDark ? p.background : Colors.white,
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}
