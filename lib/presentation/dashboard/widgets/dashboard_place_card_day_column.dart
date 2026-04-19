import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_streak_day_bubble.dart';

/// One weekday column: streak-style flame bubble and letter label.
class DashboardPlaceCardDayColumn extends StatelessWidget {
  const DashboardPlaceCardDayColumn({
    super.key,
    required this.dayLetter,
    required this.present,
    required this.isDark,
  });

  final String dayLetter;
  final bool present;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = isDark
        ? AppColors.onSurfaceVariantDark
        : AppColors.onSurfaceVariantLight;
    final labelColor = present ? AppColors.primary : muted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DashboardStreakDayBubble(
          present: present,
          isDark: isDark,
          muted: muted,
        ),
        const SizedBox(height: AppSize.spacingS),
        Text(
          dayLetter,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: labelColor,
            fontSize: AppSize.fontCaption,
            fontWeight: FontWeight.w600,
            letterSpacing: AppSize.letterSpacingLg,
          ),
        ),
      ],
    );
  }
}
