import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class AppearanceBottomSheet extends StatelessWidget {
  const AppearanceBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.duoColors;

    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) {
        final isDark = ThemeController.instance.isDarkMode;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose Appearance',
                  style: DuoTypography.sectionTitle.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Personalize how Duo looks.',
                  style: DuoTypography.secondaryLabel.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _AppearanceOptionCard(
                        title: 'Light Theme',
                        subtitle: 'Clean & bright',
                        icon: Icons.wb_sunny_rounded,
                        previewBg: DuoLightColors.background,
                        previewCard: DuoLightColors.surface,
                        previewAccent: DuoLightColors.primary,
                        isSelected: !isDark,
                        onTap: () async {
                          await ThemeController.instance.setThemeMode(
                            ThemeMode.light,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AppearanceOptionCard(
                        title: 'Dark Theme',
                        subtitle: 'Low-light comfort',
                        icon: Icons.nights_stay_rounded,
                        previewBg: DuoDarkColors.background,
                        previewCard: DuoDarkColors.surface,
                        previewAccent: DuoDarkColors.primary,
                        isSelected: isDark,
                        onTap: () async {
                          await ThemeController.instance.setThemeMode(
                            ThemeMode.dark,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AppearanceOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color previewBg;
  final Color previewCard;
  final Color previewAccent;
  final bool isSelected;
  final VoidCallback onTap;

  const _AppearanceOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.previewBg,
    required this.previewCard,
    required this.previewAccent,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.duoColors;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? palette.secondarySurface : palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? palette.primary : palette.divider,
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: previewBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.divider),
                  ),
                  child: Icon(icon, size: 19, color: previewAccent),
                ),
                AnimatedScale(
                  scale: isSelected ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: palette.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: palette.isDark ? palette.background : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Mini theme preview bar
            Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: palette.divider),
              ),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: previewAccent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: previewCard,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: DuoTypography.cardHeading.copyWith(
                fontFamily: DuoTypography.displayFont,
                fontSize: 14.5,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: DuoTypography.secondaryLabel.copyWith(
                fontFamily: DuoTypography.displayFont,
                fontSize: 11.5,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
