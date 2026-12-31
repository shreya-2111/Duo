import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class TaskCalendar extends StatelessWidget {
  final DateTime calendarMonth;
  final DateTime selectedDate;
  final Set<String> taskDateKeys;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  const TaskCalendar({
    super.key,
    required this.calendarMonth,
    required this.selectedDate,
    required this.taskDateKeys,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final monthTitle = DateFormat('MMMM yyyy').format(calendarMonth);
    final daysInMonth =
        DateUtils.getDaysInMonth(calendarMonth.year, calendarMonth.month);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.divider),
        boxShadow: p.subtleShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    color: p.primary,
                  ),
                  onPressed: onPreviousMonth,
                ),
                Text(
                  monthTitle,
                  style: DuoTypography.cardHeading.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: p.textPrimary,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: p.primary,
                  ),
                  onPressed: onNextMonth,
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 76,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: daysInMonth,
              itemBuilder: (context, idx) {
                final day = idx + 1;
                final date =
                    DateTime(calendarMonth.year, calendarMonth.month, day);
                final isSelected = date.year == selectedDate.year &&
                    date.month == selectedDate.month &&
                    date.day == selectedDate.day;
                final hasTask =
                    taskDateKeys.contains(DuoFormatters.apiDate(date));

                final weekday = DateFormat('EEE').format(date);

                return GestureDetector(
                  onTap: () => onSelectDate(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 52,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? p.primary
                          : p.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? p.primary
                            : p.divider,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          weekday,
                          style: DuoTypography.secondaryLabel.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            fontSize: 10.5,
                            color: isSelected
                                ? (p.isDark ? p.background.withValues(alpha: 0.75) : Colors.white70)
                                : p.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$day',
                          style: DuoTypography.cardHeading.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            fontSize: 15,
                            color: isSelected
                                ? (p.isDark ? p.background : Colors.white)
                                : p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasTask
                                ? (isSelected
                                    ? (p.isDark ? p.background : p.secondarySurface)
                                    : p.primary)
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
