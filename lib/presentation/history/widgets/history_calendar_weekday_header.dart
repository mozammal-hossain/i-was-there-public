import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/l10n/app_localizations.dart';

class HistoryCalendarWeekdayHeader extends StatelessWidget {
  const HistoryCalendarWeekdayHeader({
    super.key,
    required this.theme,
    required this.isDark,
  });

  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final base = [
      l10n.sun,
      l10n.mon,
      l10n.tue,
      l10n.wed,
      l10n.thu,
      l10n.fri,
      l10n.sat,
    ];
    final firstDayIndex = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final weekdays = List<String>.generate(
      7,
      (i) => base[(firstDayIndex + i) % 7],
    );
    final weekdayColor = isDark
        ? AppColors.onSurfaceVariantDark
        : AppColors.onSurfaceVariantLight;

    return Row(
      children: weekdays
          .map(
            (d) => Expanded(
              child: Center(
                child: Text(
                  d,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: AppSize.letterSpacingMd,
                    color: weekdayColor,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}
