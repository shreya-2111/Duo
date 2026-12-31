import 'package:flutter/material.dart';
import '../../../core/models/task_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final DateTime? parsedDue =
        task.dueDate != null ? DateTime.tryParse(task.dueDate!) : null;
    final String? dueLabel = parsedDue != null
        ? (task.dueTime != null && task.dueTime!.trim().isNotEmpty
            ? '${DuoFormatters.formatShortDate(parsedDue)} • ${task.dueTime!.trim()}'
            : DuoFormatters.formatShortDate(parsedDue))
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.divider),
        boxShadow: p.subtleShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Animated Checkbox
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: GestureDetector(
                    onTap: onToggle,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: task.isDone ? p.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: task.isDone
                              ? p.primary
                              : p.textMuted,
                          width: 1.8,
                        ),
                      ),
                      child: task.isDone
                          ? Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: p.isDark ? p.background : Colors.white,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Task Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: DuoTypography.bodyMedium.copyWith(
                          fontFamily: DuoTypography.displayFont,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          decoration:
                              task.isDone ? TextDecoration.lineThrough : null,
                          color: task.isDone
                              ? p.textMuted
                              : p.textPrimary,
                        ),
                        child: Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: DuoTypography.secondaryLabel.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _PriorityBadge(priority: task.priority),
                          _CategoryBadge(category: task.category),
                          if (dueLabel != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 12,
                                  color: task.isOverdue
                                      ? p.expense
                                      : p.textSecondary,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  dueLabel,
                                  style: DuoTypography.secondaryLabel.copyWith(
                                    fontFamily: DuoTypography.displayFont,
                                    fontSize: 11,
                                    fontWeight: task.isOverdue
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: task.isOverdue
                                        ? p.expense
                                        : p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          if (task.repeatType != 'NONE')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.secondarySurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                task.repeatType,
                                style: TextStyle(
                                  fontFamily: DuoTypography.displayFont,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w600,
                                  color: p.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Contextual Menu (Edit / Delete)
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 18,
                    color: p.textMuted,
                  ),
                  padding: EdgeInsets.zero,
                  color: p.elevatedSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18, color: p.primary),
                          const SizedBox(width: 10),
                          const Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18, color: p.expense),
                          const SizedBox(width: 10),
                          Text('Delete', style: TextStyle(color: p.expense)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final String priority;

  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (priority.toUpperCase()) {
      case 'HIGH':
        bg = DuoColors.expenseRed.withValues(alpha: 0.12);
        fg = DuoColors.expenseRed;
        break;
      case 'LOW':
        bg = DuoColors.sageSurface;
        fg = DuoColors.incomeGreen;
        break;
      default:
        bg = DuoColors.gold.withValues(alpha: 0.16);
        fg = DuoColors.gold;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          fontFamily: DuoTypography.displayFont,
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final String category;

  const _CategoryBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.divider),
      ),
      child: Text(
        category,
        style: TextStyle(
          fontFamily: DuoTypography.displayFont,
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: p.textSecondary,
        ),
      ),
    );
  }
}

class TaskEmptyState extends StatelessWidget {
  final IconData icon;
  final String heading;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const TaskEmptyState({
    super.key,
    required this.icon,
    required this.heading,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.divider),
        boxShadow: p.subtleShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.secondarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: p.primary, size: 26),
          ),
          const SizedBox(height: 14),
          Text(
            heading,
            textAlign: TextAlign.center,
            style: DuoTypography.cardHeading.copyWith(
              fontFamily: DuoTypography.displayFont,
              fontSize: 16,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: DuoTypography.secondaryLabel.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
