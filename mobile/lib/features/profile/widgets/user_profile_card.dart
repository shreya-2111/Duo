import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class UserProfileCard extends StatelessWidget {
  final String name;
  final String email;
  final String? memberSince;
  final VoidCallback onEditProfile;

  const UserProfileCard({
    super.key,
    required this.name,
    required this.email,
    this.memberSince,
    required this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final String initial =
        name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.divider),
        boxShadow: p.subtleShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: p.primary,
            child: Text(
              initial,
              style: DuoTypography.financialMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: p.isDark ? p.background : Colors.white,
                fontSize: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: DuoTypography.sectionTitle.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: p.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  email,
                  style: DuoTypography.secondaryLabel.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: p.textSecondary,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (memberSince != null && memberSince!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Member since $memberSince',
                    style: DuoTypography.secondaryLabel.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: p.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: onEditProfile,
            style: TextButton.styleFrom(
              foregroundColor: p.primary,
              backgroundColor: p.secondarySurface,
              side: BorderSide(color: p.primary.withValues(alpha: 0.2)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: Icon(Icons.edit_outlined, size: 15, color: p.primary),
            label: Text(
              'Edit',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: p.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
