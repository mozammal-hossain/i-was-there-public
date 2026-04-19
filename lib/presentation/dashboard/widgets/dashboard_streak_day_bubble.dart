import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_streak_day_bubble_empty.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_streak_day_bubble_filled.dart';

/// Filled flame / gradient when [present], muted outline when not.
class DashboardStreakDayBubble extends StatelessWidget {
  const DashboardStreakDayBubble({
    super.key,
    required this.present,
    required this.isDark,
    required this.muted,
    this.presentFillOverride,
    this.presenceFillColors,
    this.size,
    this.iconSize,
  });

  final bool present;
  final bool isDark;
  final Color muted;
  final Color? presentFillOverride;
  final List<Color>? presenceFillColors;
  final double? size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final diameter = size ?? AppSize.streakDayBubble;
    final flameSize = iconSize ?? AppSize.streakIconSize;
    final borderColor = muted.withValues(alpha: 0.45);
    final iconColor =
        present ? AppColors.onPrimary : muted.withValues(alpha: 0.5);

    if (!present) {
      return DashboardStreakDayBubbleEmpty(
        diameter: diameter,
        flameSize: flameSize,
        isDark: isDark,
        borderColor: borderColor,
        iconColor: iconColor,
      );
    }

    return DashboardStreakDayBubbleFilled(
      diameter: diameter,
      flameSize: flameSize,
      iconColor: iconColor,
      presenceFillColors: presenceFillColors,
      presentFillOverride: presentFillOverride,
    );
  }
}
