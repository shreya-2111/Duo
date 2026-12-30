import 'package:flutter/material.dart';
import '../../../core/models/task_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class TodayTasksSection extends StatelessWidget {
  final List<TaskModel> tasks;
  final ValueChanged<TaskModel> onToggleTask;
  final ValueChanged<TaskModel> onTapTask;
  final VoidCallback onViewAll;

  const TodayTasksSection({
    super.key,
    required this.tasks,
    required this.onToggleTask,
    required this.onTapTask,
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
            Row(
              children: [
                Text(
                  "Today's Tasks",
                  style: DuoTypography.sectionTitle.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: DuoColors.sageSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${tasks.length}',
                    style: DuoTypography.secondaryLabelMedium.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: DuoColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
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

        // Tasks List or Empty State
        if (tasks.isEmpty)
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
                    Icons.task_alt_rounded,
                    color: DuoColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'All caught up for today',
                  style: DuoTypography.cardHeading.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'No tasks scheduled for today.',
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
              children: List.generate(tasks.length, (index) {
                final task = tasks[index];
                final isLast = index == tasks.length - 1;
                return Column(
                  children: [
                    _TodayTaskRow(
                      task: task,
                      onToggle: () => onToggleTask(task),
                      onTap: () => onTapTask(task),
                    ),
                    if (!isLast)
                      const Divider(height: 1, indent: 52, endIndent: 16),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _TodayTaskRow extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const _TodayTaskRow({
    required this.task,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String? timeLabel = (task.dueTime != null && task.dueTime!.trim().isNotEmpty)
        ? task.dueTime!.trim()
        : (task.dueDate != null
            ? DuoFormatters.formatShortDate(DateTime.tryParse(task.dueDate!))
            : null);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            // Animated Checkbox
            GestureDetector(
              onTap: onToggle,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: task.isDone ? DuoColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: task.isDone ? DuoColors.primary : DuoColors.textMuted,
                    width: 1.8,
                  ),
                ),
                child: task.isDone
                    ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: DuoTypography.bodyMedium.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      fontWeight: FontWeight.w500,
                      decoration: task.isDone ? TextDecoration.lineThrough : null,
                      color: task.isDone ? DuoColors.textMuted : DuoColors.textPrimary,
                    ),
                    child: Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _PriorityTag(priority: task.priority),
                      if (timeLabel != null && timeLabel.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.schedule_rounded, size: 12, color: DuoColors.textSecondary),
                        const SizedBox(width: 3),
                        Text(
                          timeLabel,
                          style: DuoTypography.secondaryLabel.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            color: DuoColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: DuoColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _PriorityTag extends StatelessWidget {
  final String priority;

  const _PriorityTag({required this.priority});

  @override
  Widget build(BuildContext context) {
    final Color color;
    switch (priority.toUpperCase()) {
      case 'HIGH':
        color = DuoColors.priorityHigh;
        break;
      case 'LOW':
        color = DuoColors.priorityLow;
        break;
      default:
        color = DuoColors.priorityMedium;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          fontFamily: DuoTypography.displayFont,
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
