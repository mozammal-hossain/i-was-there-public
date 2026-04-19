import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/l10n/app_localizations.dart';

class BackgroundLocationFooterPrivacy extends StatelessWidget {
  const BackgroundLocationFooterPrivacy({
    super.key,
    required this.theme,
    required this.isDark,
  });

  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(context)!.backgroundLocationFooterPrivacy,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
        fontSize: AppSize.fontCaption2,
      ),
    );
  }
}
