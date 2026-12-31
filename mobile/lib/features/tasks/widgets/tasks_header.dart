import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TasksHeader extends StatelessWidget {
  final bool isCalendarView;
  final VoidCallback onToggleCalendar;
  final VoidCallback onAddTask;

  const TasksHeader({
    super.key,
    required this.isCalendarView,
    required this.onToggleCalendar,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isCalendarView) ...[
          Material(
            color: p.surface,
            shape: CircleBorder(
              side: BorderSide(color: p.divider.withValues(alpha: 0.9)),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onToggleCalendar,
              child: Tooltip(
                message: 'Back to Tasks List',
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isCalendarView ? 'Task Calendar' : 'My Tasks',
                style: DuoTypography.pageTitle.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Stay focused and get things done.',
                style: DuoTypography.secondaryLabel.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: p.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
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
        const SizedBox(width: 10),
        // Single Primary Add Task Button
        ElevatedButton.icon(
          onPressed: onAddTask,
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
            'Add Task',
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
