/// VoiceOver / TalkBack label for one day cell on the presence history calendar.
class HistoryCalendarDaySemanticInput {
  const HistoryCalendarDaySemanticInput({
    required this.selectedDay,
    required this.day,
    required this.hasPresence,
    required this.segmentsCount,
    required this.isToday,
  });

  final int? selectedDay;
  final int day;
  final bool hasPresence;
  final int segmentsCount;
  final bool isToday;
}

String historyCalendarDaySemanticLabel(HistoryCalendarDaySemanticInput input) {
  final buffer = StringBuffer();
  buffer.write('Day ${input.day}');
  if (input.hasPresence) {
    buffer.write(', present');
    if (input.segmentsCount > 1) {
      buffer.write(' (${input.segmentsCount} places)');
    }
  }
  if (input.selectedDay == input.day) buffer.write(', selected');
  if (input.isToday) buffer.write(', today');
  return buffer.toString();
}
