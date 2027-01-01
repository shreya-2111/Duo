import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final bool isSquareBox;
  final VoidCallback onTap;
  final ValueChanged<int>? onToggleChecklist;
  final VoidCallback? onTogglePin;
  final VoidCallback? onToggleFavorite;
  final VoidCallback? onArchive;
  final VoidCallback? onDelete;

  const NoteCard({
    super.key,
    required this.note,
    this.isSquareBox = false,
    required this.onTap,
    this.onToggleChecklist,
    this.onTogglePin,
    this.onToggleFavorite,
    this.onArchive,
    this.onDelete,
  });

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    if (isToday) {
      return DateFormat('h:mm a').format(dt);
    }
    return DateFormat('d MMM').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final cardColor = NoteColors.byKey(note.color).resolveBackground(p);
    final checklist = note.checklistItems;

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: note.isPinned
                  ? p.primary.withValues(alpha: 0.35)
                  : p.divider,
            ),
            boxShadow: p.subtleShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: category pill + pin/star + menu
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: p.secondarySurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      note.category,
                      style: DuoTypography.secondaryLabelMedium.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        color: p.primary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (note.isFavorite)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: p.accent,
                      ),
                    ),
                  if (note.isPinned)
                    Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: Icon(
                        Icons.push_pin_rounded,
                        size: 15,
                        color: p.primary,
                      ),
                    ),
                  PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    icon: Icon(
                      Icons.more_horiz_rounded,
                      size: 18,
                      color: p.textSecondary,
                    ),
                    color: p.elevatedSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (value) {
                      if (value == 'pin') onTogglePin?.call();
                      if (value == 'favorite') onToggleFavorite?.call();
                      if (value == 'archive') onArchive?.call();
                      if (value == 'delete') onDelete?.call();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'pin',
                        child: Row(
                          children: [
                            Icon(
                              note.isPinned
                                  ? Icons.push_pin_outlined
                                  : Icons.push_pin_rounded,
                              size: 18,
                              color: p.textPrimary,
                            ),
                            const SizedBox(width: 10),
                            Text(note.isPinned ? 'Unpin' : 'Pin note'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'favorite',
                        child: Row(
                          children: [
                            Icon(
                              note.isFavorite
                                  ? Icons.star_outline_rounded
                                  : Icons.star_rounded,
                              size: 18,
                              color: p.accent,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              note.isFavorite ? 'Remove favorite' : 'Favorite',
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'archive',
                        child: Row(
                          children: [
                            Icon(
                              Icons.archive_outlined,
                              size: 18,
                              color: p.textPrimary,
                            ),
                            const SizedBox(width: 10),
                            const Text('Archive'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: p.expense,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Delete',
                              style: TextStyle(color: p.expense),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Title
              Text(
                note.displayTitle,
                maxLines: isSquareBox ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: DuoTypography.cardHeading.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: p.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),

              // Checklist preview OR body text preview
              if (isSquareBox)
                Expanded(
                  child: _buildPreviewContent(p, checklist, maxChecklist: 2, maxBodyLines: 3),
                )
              else
                _buildPreviewContent(p, checklist, maxChecklist: 4, maxBodyLines: 4),
              const SizedBox(height: 8),

              // Footer timestamp
              Text(
                _formatDate(note.updatedAt),
                style: DuoTypography.secondaryLabel.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: p.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewContent(
    DuoPalette p,
    List<NoteChecklistItem> checklist, {
    required int maxChecklist,
    required int maxBodyLines,
  }) {
    if (checklist.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ...checklist.take(maxChecklist).map((item) {
            return InkWell(
              onTap: onToggleChecklist == null
                  ? null
                  : () => onToggleChecklist!(item.lineIndex),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      item.isChecked
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 15,
                      color: item.isChecked ? p.primary : p.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.text.isEmpty ? 'Untitled item' : item.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DuoTypography.secondaryLabel.copyWith(
                          fontFamily: DuoTypography.bodyFont,
                          color:
                              item.isChecked ? p.textMuted : p.textSecondary,
                          decoration: item.isChecked
                              ? TextDecoration.lineThrough
                              : null,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (checklist.length > maxChecklist)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '+${checklist.length - maxChecklist} more',
                style: DuoTypography.secondaryLabel.copyWith(
                  fontSize: 11,
                  color: p.textMuted,
                ),
              ),
            ),
        ],
      );
    }

    if (note.previewText.isNotEmpty) {
      return Text(
        note.previewText,
        maxLines: maxBodyLines,
        overflow: TextOverflow.ellipsis,
        style: DuoTypography.secondaryLabel.copyWith(
          fontFamily: DuoTypography.bodyFont,
          color: p.textSecondary,
          fontSize: 12.5,
          height: 1.4,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
