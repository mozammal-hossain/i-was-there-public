import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/domain/places/entities/place.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_place_card_header.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_place_card_presence_panel.dart';

class DashboardPlaceCard extends StatelessWidget {
  const DashboardPlaceCard({
    super.key,
    required this.place,
    required this.isDark,
    required this.onTap,
  });

  final Place place;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark
        ? AppColors.neutralDotDark.withValues(alpha: 0.55)
        : AppColors.neutralDot;
    return Card(
      color: isDark ? AppColors.cardDark : Colors.white,
      elevation: AppSize.elevationCard,
      surfaceTintColor: Colors.transparent,
      shadowColor: isDark
          ? Colors.black.withValues(alpha: 0.55)
          : Colors.black.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSize.radiusCard),
        side: BorderSide(color: borderColor, width: AppSize.borderWidth),
      ),
      margin: const EdgeInsets.only(bottom: AppSize.spacingM3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSize.radiusCard),
        child: Padding(
          padding: const EdgeInsets.all(AppSize.spacingXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardPlaceCardHeader(
                place: place,
                isDark: isDark,
              ),
              const SizedBox(height: AppSize.spacingL),
              DashboardPlaceCardPresencePanel(
                place: place,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
