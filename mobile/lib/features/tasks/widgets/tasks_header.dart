import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TasksHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final bool isCalendarView;
  final VoidCallback onToggleCalendar;
  final VoidCallback onAddTask;

  const TasksHeader({
    super.key,
    this.onBack,
    required this.isCalendarView,
    required this.onToggleCalendar,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final showBack =
        isCalendarView || onBack != null || Navigator.canPop(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showBack) ...[
          Material(
            color: p.surface,
            shape: CircleBorder(
              side: BorderSide(color: p.divider.withValues(alpha: 0.9)),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isCalendarView
                  ? onToggleCalendar
                  : (onBack ?? () => Navigator.of(context).maybePop()),
              child: Tooltip(
                message: isCalendarView ? 'Back to Tasks List' : 'Back',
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
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            isCalendarView ? 'Task Calendar' : 'My Tasks',
            style: DuoTypography.pageTitle.copyWith(
              fontFamily: DuoTypography.displayFont,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Calendar Shortcut
        Material(
          color: isCalendarView ? p.secondarySurface : p.surface,
          shape: CircleBorder(
            side: BorderSide(
              color: isCalendarView
                  ? p.primary.withValues(alpha: 0.35)
                  : p.divider.withValues(alpha: 0.9),
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onToggleCalendar,
            child: Tooltip(
              message: isCalendarView ? 'List View' : 'Calendar View',
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  isCalendarView
                      ? Icons.view_agenda_rounded
                      : Icons.calendar_month_rounded,
                  size: 20,
                  color: p.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
