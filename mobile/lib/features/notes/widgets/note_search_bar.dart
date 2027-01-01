import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';

class NoteSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool hasActiveFilter;
  final VoidCallback onFilterTap;
  final NoteSortOption currentSort;
  final VoidCallback onSortTap;

  const NoteSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.hasActiveFilter,
    required this.onFilterTap,
    required this.currentSort,
    required this.onSortTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final hasQuery = controller.text.isNotEmpty;
    final isSortedCustom = currentSort != NoteSortOption.recentlyUpdated;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.divider),
              boxShadow: p.subtleShadow,
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: DuoTypography.body.copyWith(color: p.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search notes...',
                hintStyle: DuoTypography.body.copyWith(
                  color: p.textMuted,
                  fontSize: 13.5,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: p.textSecondary,
                ),
                suffixIcon: hasQuery
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: p.textSecondary,
                        ),
                        onPressed: onClear,
                        tooltip: 'Clear search',
                      )
                    : null,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _ActionChipButton(
          icon: Icons.tune_rounded,
          label: 'Filter',
          isActive: hasActiveFilter,
          onTap: onFilterTap,
        ),
        const SizedBox(width: 8),
        _ActionChipButton(
          icon: Icons.sort_rounded,
          label: 'Sort',
          isActive: isSortedCustom,
          onTap: onSortTap,
        ),
      ],
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ActionChipButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Material(
      color: isActive ? p.secondarySurface : p.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? p.primary.withValues(alpha: 0.5) : p.divider,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isActive ? p.primary : p.textPrimary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: isActive ? p.primary : p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
