import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';

class MonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final DateTimeRange? selectedDateRange;
  final bool canGoNext;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onPickDateRange;
  final VoidCallback onResetRange;

  const MonthSelector({
    super.key,
    required this.selectedMonth,
    this.selectedDateRange,
    required this.canGoNext,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onPickDateRange,
    required this.onResetRange,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final bool hasRange = selectedDateRange != null;
    final String label = hasRange
        ? '${DateFormat('dd MMM').format(selectedDateRange!.start)} – ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}'
        : DateFormat('MMMM yyyy').format(selectedMonth);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.divider),
        boxShadow: p.subtleShadow,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onPreviousMonth,
            icon: const Icon(Icons.chevron_left_rounded, size: 22),
            color: p.textPrimary,
            tooltip: 'Previous Month',
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            child: Center(
              child: Text(
                label,
                style: DuoTypography.cardHeading.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          IconButton(
            onPressed: canGoNext ? onNextMonth : null,
            icon: const Icon(Icons.chevron_right_rounded, size: 22),
            color: canGoNext
                ? p.textPrimary
                : p.textMuted.withValues(alpha: 0.4),
            tooltip: 'Next Month',
            visualDensity: VisualDensity.compact,
          ),
          Container(
            height: 20,
            width: 1,
            color: p.divider,
            margin: const EdgeInsets.symmetric(horizontal: 4),
          ),
          IconButton(
            onPressed: hasRange ? onResetRange : onPickDateRange,
            icon: Icon(
              hasRange ? Icons.close_rounded : Icons.calendar_today_rounded,
              size: 18,
            ),
            color: hasRange ? p.expense : p.primary,
            tooltip: hasRange ? 'Clear Date Range' : 'Select Date Range',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
