import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/note_model.dart';

class NoteCategoryFilter extends StatelessWidget {
  final String selectedCategory;
  final bool favoritesOnly;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onFavoritesToggle;

  const NoteCategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.favoritesOnly,
    required this.onCategorySelected,
    required this.onFavoritesToggle,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final categories = ['All', ...NoteCategories.all];

    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // Favorites quick filter chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: favoritesOnly,
              onSelected: (_) => onFavoritesToggle(),
              showCheckmark: false,
              avatar: Icon(
                favoritesOnly ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 16,
                color: favoritesOnly
                    ? (p.isDark ? p.background : Colors.white)
                    : p.accent,
              ),
              label: const Text('Favorites'),
              labelStyle: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: favoritesOnly
                    ? (p.isDark ? p.background : Colors.white)
                    : p.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              backgroundColor: p.surface,
              selectedColor: p.primary,
              side: BorderSide(
                color: favoritesOnly ? p.primary : p.divider,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          ...categories.map((cat) {
            final isSelected = !favoritesOnly && selectedCategory == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: isSelected,
                onSelected: (_) => onCategorySelected(cat),
                showCheckmark: false,
                label: Text(cat),
                labelStyle: DuoTypography.secondaryLabelMedium.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: isSelected
                      ? (p.isDark ? p.background : Colors.white)
                      : p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: p.surface,
                selectedColor: p.primary,
                side: BorderSide(
                  color: isSelected ? p.primary : p.divider,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            );
          }),
        ],
      ),
    );
  }
}
