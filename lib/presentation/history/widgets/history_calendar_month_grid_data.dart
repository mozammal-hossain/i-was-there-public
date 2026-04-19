import 'package:flutter/material.dart';

/// Parameters for [HistoryCalendarMonthGrid] (single bundle; avoids long arg lists).
class HistoryCalendarMonthGridData {
  const HistoryCalendarMonthGridData({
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
}
