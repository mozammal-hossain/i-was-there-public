import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';

/// Up to three place-colored dots (+N) when a day has presence at multiple places.
class HistoryCalendarDaySegments extends StatelessWidget {
  const HistoryCalendarDaySegments({
    super.key,
    required this.viewMonth,
    required this.day,
    required this.presenceByDayPerPlace,
    required this.selectedPlaceId,
    required this.placeColors,
    required this.theme,
    required this.isDark,
  });

  final DateTime viewMonth;
  final int day;
  final Map<DateTime, Map<String, bool>> presenceByDayPerPlace;
  final String? selectedPlaceId;
  final Map<String, Color> placeColors;
  final ThemeData theme;
  final bool isDark;

  static const int _maxSegments = 3;

  @override
  Widget build(BuildContext context) {
    final date = DateTime(viewMonth.year, viewMonth.month, day);
    final segments = presenceByDayPerPlace[date] ?? {};
    final presentPlaces = segments.entries
        .where(
          (e) =>
              e.value && (selectedPlaceId == null || e.key == selectedPlaceId),
        )
        .toList();
    if (presentPlaces.isEmpty) return const SizedBox.shrink();
    final display = presentPlaces.take(_maxSegments).toList();
    final extra = presentPlaces.length - display.length;
    final labelColor =
        isDark ? AppColors.onSurfaceDark : AppColors.onSurfaceLight;

    return Padding(
      padding: const EdgeInsets.only(top: AppSize.spacingXs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final entry in display)
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: placeColors[entry.key] ?? AppColors.primary,
              ),
              width: AppSize.spacingM2,
              height: AppSize.spacingM2,
              margin: const EdgeInsets.symmetric(horizontal: AppSize.radiusXs),
            ),
          if (extra > 0)
            Text(
              '+$extra',
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
              ),
            ),
        ],
      ),
    );
  }
}
