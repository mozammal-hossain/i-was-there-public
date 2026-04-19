import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';

class DashboardStreakDayBubbleFilled extends StatelessWidget {
  const DashboardStreakDayBubbleFilled({
    super.key,
    required this.diameter,
    required this.flameSize,
    required this.iconColor,
    required this.presenceFillColors,
    required this.presentFillOverride,
  });

  final double diameter;
  final double flameSize;
  final Color iconColor;
  final List<Color>? presenceFillColors;
  final Color? presentFillOverride;

  @override
  Widget build(BuildContext context) {
    final fills = presenceFillColors;
    Gradient? gradient;
    Color? solidFill;
    if (fills != null && fills.length >= 2) {
      gradient = LinearGradient(
        colors: fills,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (fills != null && fills.length == 1) {
      solidFill = fills[0];
    } else {
      solidFill = presentFillOverride ?? AppColors.primary;
    }

    final shadowBase = fills != null && fills.length >= 2
        ? Color.lerp(fills.first, fills.last, 0.5)!
        : solidFill!;

    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: gradient == null ? solidFill : null,
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color: shadowBase.withValues(alpha: 0.38),
            blurRadius: AppSize.spacingM,
            offset: Offset(0, AppSize.spacingXs),
          ),
        ],
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        size: flameSize,
        color: iconColor,
      ),
    );
  }
}
