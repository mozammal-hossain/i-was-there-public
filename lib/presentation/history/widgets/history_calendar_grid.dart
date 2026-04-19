import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_month_grid.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_month_grid_data.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_weekday_header.dart';

class HistoryCalendarGrid extends StatelessWidget {
  const HistoryCalendarGrid({
    super.key,
    required this.viewMonth,
    required this.daysInMonth,
    required this.firstWeekday,
    required this.presenceByDayPerPlace,
    this.syncedDays = const {},
    required this.hasPresence,
    required this.isToday,
    required this.selectedDay,
    required this.theme,
    required this.isDark,
    required this.onDayTap,
    this.onDayLongPress,
    this.selectedPlaceId,
    this.placeColors = const {},
  });

  final DateTime viewMonth;
  final int daysInMonth;
  final int firstWeekday;
  final Map<DateTime, Map<String, bool>> presenceByDayPerPlace;
  final Map<DateTime, Set<String>> syncedDays;
  final bool Function(int day) hasPresence;
  final bool Function(int day) isToday;
  final int? selectedDay;
  final ThemeData theme;
  final bool isDark;
  final void Function(int day) onDayTap;
  final void Function(int day)? onDayLongPress;
  final String? selectedPlaceId;
  final Map<String, Color> placeColors;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HistoryCalendarWeekdayHeader(theme: theme, isDark: isDark),
        const SizedBox(height: AppSize.spacingM),
        HistoryCalendarMonthGrid(
          data: HistoryCalendarMonthGridData(
            viewMonth: viewMonth,
            daysInMonth: daysInMonth,
            firstWeekday: firstWeekday,
            presenceByDayPerPlace: presenceByDayPerPlace,
            syncedDays: syncedDays,
            hasPresence: hasPresence,
            isToday: isToday,
            selectedDay: selectedDay,
            theme: theme,
            isDark: isDark,
            onDayTap: onDayTap,
            onDayLongPress: onDayLongPress,
            selectedPlaceId: selectedPlaceId,
            placeColors: placeColors,
          ),
        ),
      ],
    );
  }
}
