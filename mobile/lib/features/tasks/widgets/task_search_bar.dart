import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TaskSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final int activeFilterCount;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onFilterTap;

  const TaskSearchBar({
    super.key,
    required this.controller,
    required this.searchQuery,
    required this.activeFilterCount,
    required this.onChanged,
    required this.onClear,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final bool hasFilters = activeFilterCount > 0;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: DuoTypography.body.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Search tasks, description, category...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: p.primary,
                size: 20,
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: onClear,
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: hasFilters ? p.primary : p.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onFilterTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: hasFilters ? p.primary : p.divider,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: hasFilters
                        ? (p.isDark ? p.background : Colors.white)
                        : p.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    hasFilters ? 'Filter ($activeFilterCount)' : 'Filter',
                    style: DuoTypography.button.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      fontSize: 13,
                      color: hasFilters
                          ? (p.isDark ? p.background : Colors.white)
                          : p.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class TaskFilterTabs extends StatelessWidget {
  final List<String> tabs;
  final String selectedTab;
  final ValueChanged<String> onSelectTab;

  const TaskFilterTabs({
    super.key,
    required this.tabs,
    required this.selectedTab,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final isSelected = tab == selectedTab;
          return GestureDetector(
            onTap: () => onSelectTab(tab),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? p.primary : p.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? p.primary : p.divider,
                ),
              ),
              child: Center(
                child: Text(
                  tab,
                  style: DuoTypography.secondaryLabelMedium.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: isSelected
                        ? (p.isDark ? p.background : Colors.white)
                        : p.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
