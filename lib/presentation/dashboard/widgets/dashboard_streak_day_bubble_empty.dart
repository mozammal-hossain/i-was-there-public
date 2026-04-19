import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';

class DashboardStreakDayBubbleEmpty extends StatelessWidget {
  const DashboardStreakDayBubbleEmpty({
    super.key,
    required this.diameter,
    required this.flameSize,
    required this.isDark,
    required this.borderColor,
    required this.iconColor,
  });

  final double diameter;
  final double flameSize;
  final bool isDark;
  final Color borderColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark
            ? AppColors.neutralDotDark.withValues(alpha: 0.4)
            : AppColors.neutralDot,
        border: Border.all(
          color: borderColor,
          width: AppSize.borderWidth,
        ),
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        size: flameSize,
        color: iconColor,
      ),
    );
  }
}
