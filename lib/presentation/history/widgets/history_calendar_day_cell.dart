import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/presentation/history/utils/history_calendar_place_colors.dart';
import 'package:i_was_there/presentation/history/widgets/history_calendar_day_cell_layout.dart';

class HistoryCalendarDayCell extends StatelessWidget {
  const HistoryCalendarDayCell({
    super.key,
    required this.viewMonth,
    required this.day,
    required this.hasPresence,
    required this.segmentsCount,
    required this.presenceByDayPerPlace,
    required this.selectedPlaceId,
    required this.placeColors,
    required this.isDark,
    required this.theme,
    required this.isSynced,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
    this.onLongPress,
    required this.semanticsLabel,
  });

  final DateTime viewMonth;
  final int day;
  final bool hasPresence;
  final int segmentsCount;
  final Map<DateTime, Map<String, bool>> presenceByDayPerPlace;
  final String? selectedPlaceId;
  final Map<String, Color> placeColors;
  final bool isDark;
  final ThemeData theme;
  final bool isSynced;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final muted = isDark ? AppColors.onSurfaceVariantDark : AppColors.onSurfaceVariantLight;
    final showRing = (isToday || isSelected) && !isSynced;
    final dayDate = DateTime(viewMonth.year, viewMonth.month, day);
    final palette = historyCalendarDayPalette(
      HistoryCalendarDayPaletteInput(
        dayDate: dayDate,
        hasPresence: hasPresence,
        isSynced: isSynced,
        muted: muted,
        presenceByDayPerPlace: presenceByDayPerPlace,
        selectedPlaceId: selectedPlaceId,
        placeColors: placeColors,
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppSize.radiusL),
        child: Semantics(
          label: semanticsLabel,
          button: true,
          child: HistoryCalendarDayCellLayout(
            viewMonth: viewMonth,
            day: day,
            hasPresence: hasPresence,
            segmentsCount: segmentsCount,
            presenceByDayPerPlace: presenceByDayPerPlace,
            selectedPlaceId: selectedPlaceId,
            placeColors: placeColors,
            theme: theme,
            isDark: isDark,
            isSynced: isSynced,
            isSelected: isSelected,
            isToday: isToday,
            palette: palette,
            showRing: showRing,
            muted: muted,
          ),
        ),
      ),
    );
  }
}
