import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ProfileHeader extends StatelessWidget {
  final VoidCallback? onBack;

  const ProfileHeader({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (onBack != null) ...[
          Material(
            color: p.surface,
            shape: CircleBorder(
              side: BorderSide(color: p.divider),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: p.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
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
          ),
        ),
      ],
    );
  }
}
