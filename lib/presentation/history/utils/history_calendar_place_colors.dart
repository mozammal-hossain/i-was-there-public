import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';

List<Color> historyCalendarPresenceFillColors({
  required DateTime dayDate,
  required Map<DateTime, Map<String, bool>> presenceByDayPerPlace,
  required String? selectedPlaceId,
  required Map<String, Color> placeColors,
}) {
  final segments = presenceByDayPerPlace[dayDate] ?? {};
  final ids = segments.entries
      .where(
        (e) =>
            e.value &&
            (selectedPlaceId == null || e.key == selectedPlaceId),
      )
      .map((e) => e.key)
      .toList()
    ..sort();
  return [
    for (final id in ids) placeColors[id] ?? AppColors.primary,
  ];
}

class HistoryCalendarDayPaletteInput {
  const HistoryCalendarDayPaletteInput({
    required this.dayDate,
    required this.hasPresence,
    required this.isSynced,
    required this.muted,
    required this.presenceByDayPerPlace,
    required this.selectedPlaceId,
    required this.placeColors,
  });

  final DateTime dayDate;
  final bool hasPresence;
  final bool isSynced;
  final Color muted;
  final Map<DateTime, Map<String, bool>> presenceByDayPerPlace;
  final String? selectedPlaceId;
  final Map<String, Color> placeColors;
}

class HistoryCalendarDayPaletteResult {
  const HistoryCalendarDayPaletteResult({
    required this.dayLabelColor,
    required this.presenceFillColors,
    required this.bubbleFallbackOverride,
  });

  final Color dayLabelColor;
  final List<Color>? presenceFillColors;
  final Color? bubbleFallbackOverride;
}

HistoryCalendarDayPaletteResult historyCalendarDayPalette(
  HistoryCalendarDayPaletteInput input,
) {
  final fillColors = historyCalendarPresenceFillColors(
    dayDate: input.dayDate,
    presenceByDayPerPlace: input.presenceByDayPerPlace,
    selectedPlaceId: input.selectedPlaceId,
    placeColors: input.placeColors,
  );
  if (!input.hasPresence) {
    return HistoryCalendarDayPaletteResult(
      dayLabelColor: input.muted,
      presenceFillColors: null,
      bubbleFallbackOverride: null,
    );
  }
  final fallback = fillColors.isEmpty
      ? (input.isSynced ? AppColors.calendarSynced : AppColors.primary)
      : null;
  final label = _historyCalendarDayLabelColor(
    fillColors: fillColors,
    isSynced: input.isSynced,
  );
  return HistoryCalendarDayPaletteResult(
    dayLabelColor: label,
    presenceFillColors: fillColors,
    bubbleFallbackOverride: fallback,
  );
}

Color _historyCalendarDayLabelColor({
  required List<Color> fillColors,
  required bool isSynced,
}) {
  if (fillColors.length >= 2) return AppColors.primary;
  if (fillColors.length == 1) return fillColors[0];
  return isSynced ? AppColors.calendarSynced : AppColors.primary;
}
