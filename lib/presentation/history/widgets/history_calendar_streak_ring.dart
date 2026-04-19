import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_streak_day_bubble.dart';

/// Streak flame bubble with optional primary ring (today / selected, not synced).
class HistoryCalendarStreakRing extends StatelessWidget {
  const HistoryCalendarStreakRing({
    super.key,
    required this.showRing,
    required this.hasPresence,
    required this.isDark,
    required this.muted,
    this.presenceFillColors,
    this.presentFillOverride,
  });

  final bool showRing;
  final bool hasPresence;
  final bool isDark;
  final Color muted;
  final List<Color>? presenceFillColors;
  final Color? presentFillOverride;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: showRing
            ? Border.all(
                color: AppColors.primary,
                width: AppSize.spacingXs,
              )
            : null,
      ),
      child: DashboardStreakDayBubble(
        present: hasPresence,
        isDark: isDark,
        muted: muted,
        presenceFillColors: presenceFillColors,
        presentFillOverride: presentFillOverride,
        size: AppSize.streakCalendarBubble,
        iconSize: AppSize.streakCalendarIconSize,
      ),
    );
  }
}
