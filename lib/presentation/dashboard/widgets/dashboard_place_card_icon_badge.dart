import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/domain/places/entities/place.dart';
import 'package:i_was_there/presentation/dashboard/utils/place_card_icon.dart';

class DashboardPlaceCardIconBadge extends StatelessWidget {
  const DashboardPlaceCardIconBadge({
    super.key,
    required this.place,
    required this.isDark,
  });

  final Place place;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSize.avatarLg,
      height: AppSize.avatarLg,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(AppSize.radiusXl),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: isDark ? 0.45 : 0.22),
          width: AppSize.borderWidth,
        ),
      ),
      child: Icon(
        placeCardIconFor(place),
        color: AppColors.primary,
        size: AppSize.iconL,
      ),
    );
  }
}
