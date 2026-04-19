import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/presentation/history/utils/history_calendar_semantics.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_day_cell.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_month_grid_data.dart';

class HistoryCalendarMonthGrid extends StatelessWidget {
  const HistoryCalendarMonthGrid({
    super.key,
    required this.data,
  });

  final HistoryCalendarMonthGridData data;

  @override
  Widget build(BuildContext context) {
    final d = data;
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 7,
      mainAxisSpacing: AppSize.spacingM,
      crossAxisSpacing: AppSize.spacingM,
      childAspectRatio: AppSize.calendarGridChildAspectRatio,
      children: [
        ...List.filled(d.firstWeekday, const SizedBox.shrink()),
        ...List.generate(d.daysInMonth, (i) {
          final day = i + 1;
          final hasP = d.hasPresence(day);
          final dayDate = DateTime(d.viewMonth.year, d.viewMonth.month, day);
          final segments = d.presenceByDayPerPlace[dayDate] ?? {};
          final segmentsCount = segments.values.where((v) => v).length;
          final isSelected = d.selectedDay == day;
          final today = d.isToday(day);
          final syncedForDay = d.syncedDays[dayDate] ?? {};
          var isSynced = false;
          if (d.selectedPlaceId != null) {
            isSynced = syncedForDay.contains(d.selectedPlaceId);
          } else {
            final presentCountForDay = segments.values.where((v) => v).length;
            isSynced =
                presentCountForDay > 0 && syncedForDay.isNotEmpty;
          }

          return HistoryCalendarDayCell(
            viewMonth: d.viewMonth,
            day: day,
            hasPresence: hasP,
            segmentsCount: segmentsCount,
            presenceByDayPerPlace: d.presenceByDayPerPlace,
            selectedPlaceId: d.selectedPlaceId,
            placeColors: d.placeColors,
            isDark: d.isDark,
            theme: d.theme,
            isSynced: isSynced,
            isSelected: isSelected,
            isToday: today,
            onTap: () => d.onDayTap(day),
            onLongPress: d.onDayLongPress == null
                ? null
                : () => d.onDayLongPress!(day),
            semanticsLabel: historyCalendarDaySemanticLabel(
              HistoryCalendarDaySemanticInput(
                selectedDay: d.selectedDay,
                day: day,
                hasPresence: hasP,
                segmentsCount: segmentsCount,
                isToday: today,
              ),
            ),
          );
        }),
      ],
    );
  }
}
