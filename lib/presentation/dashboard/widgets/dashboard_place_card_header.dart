import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/domain/places/entities/place.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_place_card_icon_badge.dart';

class DashboardPlaceCardHeader extends StatelessWidget {
  const DashboardPlaceCardHeader({
    super.key,
    required this.place,
    required this.isDark,
  });

  final Place place;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final muted = isDark
        ? AppColors.onSurfaceVariantDark
        : AppColors.onSurfaceVariantLight;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        DashboardPlaceCardIconBadge(place: place, isDark: isDark),
        const SizedBox(width: AppSize.spacingM),
        Text(
          place.name,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: onSurface,
          ),
        ),
        const Spacer(),
        Icon(
          Icons.more_vert,
          color: muted,
          size: AppSize.iconM,
        ),
      ],
    );
  }
}
