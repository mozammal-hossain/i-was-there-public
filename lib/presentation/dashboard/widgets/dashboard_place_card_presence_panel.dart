import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/domain/places/entities/place.dart';
import 'package:i_was_there/l10n/app_localizations.dart';
import 'package:i_was_there/presentation/dashboard/widgets/dashboard_place_card_day_column.dart';

const _kWeekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class DashboardPlaceCardPresencePanel extends StatelessWidget {
  const DashboardPlaceCardPresencePanel({
    super.key,
    required this.place,
    required this.isDark,
  });

  final Place place;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final muted = isDark
        ? AppColors.onSurfaceVariantDark
        : AppColors.onSurfaceVariantLight;
    final innerBg = isDark
        ? Color.alphaBlend(
            Colors.black.withValues(alpha: 0.28),
            AppColors.cardDark,
          )
        : Color.alphaBlend(
            AppColors.primary.withValues(alpha: 0.11),
            Colors.white,
          );
    final innerBorder = isDark
        ? AppColors.primary.withValues(alpha: 0.38)
        : AppColors.primary.withValues(alpha: 0.16);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSize.spacingL),
      decoration: BoxDecoration(
        color: innerBg,
        borderRadius: BorderRadius.circular(AppSize.radiusL),
        border: Border.all(color: innerBorder, width: AppSize.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.dashboardPast7Days,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: muted,
                  fontSize: AppSize.fontSmall,
                  letterSpacing: AppSize.letterSpacingLg,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                l10n.dashboardWeeklyPresencePercent(place.weeklyPresencePercent),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  fontSize: AppSize.fontSmall,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSize.spacingM3),
          Row(
            children: List.generate(7, (i) {
              final present = i < place.weeklyPresence.length
                  ? place.weeklyPresence[i]
                  : false;
              return Expanded(
                child: DashboardPlaceCardDayColumn(
                  dayLetter: _kWeekdayLetters[i],
                  present: present,
                  isDark: isDark,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
