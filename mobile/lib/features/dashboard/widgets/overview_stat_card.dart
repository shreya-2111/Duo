import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class OverviewStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  const OverviewStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: DuoColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DuoColors.border),
        boxShadow: DuoColors.subtleShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: accentColor, size: 18),
                    ),
                    Icon(
                      Icons.arrow_outward_rounded,
                      size: 15,
                      color: DuoColors.textMuted.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  value,
                  style: DuoTypography.statValue.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: DuoColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: DuoTypography.secondaryLabel.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: DuoColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
