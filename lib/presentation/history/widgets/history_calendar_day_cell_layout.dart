import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/presentation/history/utils/history_calendar_place_colors.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_day_segments.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_streak_ring.dart';

class HistoryCalendarDayCellLayout extends StatelessWidget {
  const HistoryCalendarDayCellLayout({
    super.key,
    required this.viewMonth,
    required this.day,
    required this.hasPresence,
    required this.segmentsCount,
    required this.presenceByDayPerPlace,
    required this.selectedPlaceId,
    required this.placeColors,
    required this.theme,
    required this.isDark,
    required this.isSynced,
    required this.isSelected,
    required this.isToday,
    required this.palette,
    required this.showRing,
    required this.muted,
  });

  final DateTime viewMonth;
  final int day;
  final bool hasPresence;
  final int segmentsCount;
  final Map<DateTime, Map<String, bool>> presenceByDayPerPlace;
  final String? selectedPlaceId;
  final Map<String, Color> placeColors;
  final ThemeData theme;
  final bool isDark;
  final bool isSynced;
  final bool isSelected;
  final bool isToday;
  final HistoryCalendarDayPaletteResult palette;
  final bool showRing;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        HistoryCalendarStreakRing(
          showRing: showRing,
          hasPresence: hasPresence,
          isDark: isDark,
          muted: muted,
          presenceFillColors: hasPresence ? palette.presenceFillColors : null,
          presentFillOverride: palette.bubbleFallbackOverride,
        ),
        const SizedBox(height: AppSize.spacingXs),
        Text(
          '$day',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: (isSelected || isToday || (isSynced && hasPresence))
                ? FontWeight.bold
                : FontWeight.w500,
            color: palette.dayLabelColor,
          ),
        ),
        if (segmentsCount > 0)
          HistoryCalendarDaySegments(
            viewMonth: viewMonth,
            day: day,
            presenceByDayPerPlace: presenceByDayPerPlace,
            selectedPlaceId: selectedPlaceId,
            placeColors: placeColors,
            theme: theme,
            isDark: isDark,
          ),
      ],
    );
  }
}
