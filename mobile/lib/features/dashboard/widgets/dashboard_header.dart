import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';

class DashboardHeader extends StatelessWidget {
  final String firstName;
  final int unreadNotifications;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const DashboardHeader({
    super.key,
    required this.firstName,
    this.unreadNotifications = 0,
    this.onNotificationTap,
    this.onProfileTap,
  });

  String _timeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final todayLabel = DateFormat('EEE, d MMM yyyy').format(DateTime.now());
    final initial = firstName.trim().isNotEmpty ? firstName.trim()[0].toUpperCase() : 'U';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Brand + Actions Bar
        Row(
          children: [
            Image.asset(
              'assets/icons/DUO_icon-only.png',
              width: 32,
              height: 32,
              fit: BoxFit.contain,
              semanticLabel: 'Duo Logo',
            ),
            const SizedBox(width: 10),
            Text(
              'Duo',
              style: DuoTypography.sectionTitle.copyWith(
                fontFamily: DuoTypography.displayFont,
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: DuoColors.deepForest,
              ),
            ),
            const Spacer(),
            // Notification Icon Button
            Material(
              color: DuoColors.surface,
              shape: CircleBorder(
                side: BorderSide(color: DuoColors.border.withValues(alpha: 0.9)),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onNotificationTap,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        size: 20,
                        color: DuoColors.textPrimary,
                      ),
                      if (unreadNotifications > 0)
                        Positioned(
                          top: 9,
                          right: 10,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: DuoColors.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Profile Avatar
            Material(
              color: DuoColors.sageSurface,
              shape: CircleBorder(
                side: BorderSide(color: DuoColors.primary.withValues(alpha: 0.2)),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onProfileTap,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Text(
                      initial,
                      style: DuoTypography.cardHeading.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        color: DuoColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Personalized Time Greeting + Current Date
        Text(
          '${_timeBasedGreeting()} $firstName',
          style: DuoTypography.pageTitle.copyWith(
            fontFamily: DuoTypography.displayFont,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: DuoColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          todayLabel,
          style: DuoTypography.secondaryLabelMedium.copyWith(
            fontFamily: DuoTypography.displayFont,
            color: DuoColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
