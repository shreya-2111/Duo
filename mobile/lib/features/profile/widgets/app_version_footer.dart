import 'package:flutter/material.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/theme/app_theme.dart';

class AppVersionFooter extends StatelessWidget {
  const AppVersionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Center(
      child: Column(
        children: [
          Image.asset(
            'assets/icons/DUO_icon-only.png',
            width: 34,
            height: 34,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 8),
          Text(
            'Duo',
            style: DuoTypography.cardHeading.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Personal Finance & Productivity • v${ApiConstants.currentVersion}',
            style: DuoTypography.secondaryLabel.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
