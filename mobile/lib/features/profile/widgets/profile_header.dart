import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile',
          style: DuoTypography.pageTitle.copyWith(
            fontFamily: DuoTypography.displayFont,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Manage your account and preferences.',
          style: DuoTypography.secondaryLabel.copyWith(
            fontFamily: DuoTypography.displayFont,
            color: p.textSecondary,
          ),
        ),
      ],
    );
  }
}
