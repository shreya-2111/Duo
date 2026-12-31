import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ProductivityOverviewCard extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;

  const ProductivityOverviewCard({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
  });

  @override
  Widget build(BuildContext context) {
    final double completionPercentage =
        totalTasks > 0 ? (completedTasks / totalTasks * 100.0) : 0.0;
    final double progressTarget =
        totalTasks > 0 ? (completedTasks / totalTasks).clamp(0.0, 1.0) : 0.0;

    final String statusLabel = totalTasks == 0
        ? 'Ready'
        : (completionPercentage >= 80
            ? 'Great Momentum'
            : (completionPercentage >= 40 ? 'In Progress' : 'Getting Started'));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: DuoColors.primary,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: DuoColors.deepForest.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Productivity Overview',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 13,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: DuoTypography.secondaryLabelMedium.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: DuoColors.sageSurface,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${completionPercentage.toStringAsFixed(0)}%',
                style: DuoTypography.financialDisplay.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'completed',
                style: DuoTypography.body.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progressTarget),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    DuoColors.sageSurface,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$completedTasks Completed',
                  style: DuoTypography.secondaryLabelMedium.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ),
              Text(
                '$pendingTasks Remaining',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  fontFamily: DuoTypography.displayFont,
                  color: DuoColors.sageSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
