import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title,
            style: DuoTypography.secondaryLabelMedium.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.divider),
            boxShadow: p.subtleShadow,
          ),
          child: Column(
            children: List.generate(children.length, (i) {
              final isLast = i == children.length - 1;
              return Column(
                children: [
                  children[i],
                  if (!isLast)
                    const Divider(height: 1, indent: 56, endIndent: 16),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final String? trailingValue;
  final VoidCallback? onTap;

  const SettingsTile({
    super.key,
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: iconColor ?? p.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: DuoTypography.bodyMedium.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                      color: p.textPrimary,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: DuoTypography.secondaryLabel.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        color: p.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingValue != null) ...[
              Text(
                trailingValue!,
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
            ],
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: p.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}

class NotificationSettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const NotificationSettingTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 21, color: p.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: DuoTypography.bodyMedium.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.5,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: DuoTypography.secondaryLabel.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: p.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            activeTrackColor: p.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
