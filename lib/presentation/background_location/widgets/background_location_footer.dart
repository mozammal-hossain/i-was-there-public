import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';

import 'background_location_footer_ctas.dart';
import 'background_location_footer_privacy.dart';

class BackgroundLocationFooter extends StatelessWidget {
  const BackgroundLocationFooter({
    super.key,
    this.onAllowLocation,
    this.onOpenAppSettings,
    this.onLater,
    required this.theme,
    required this.isDark,
  });

  final VoidCallback? onAllowLocation;
  final VoidCallback? onOpenAppSettings;
  final VoidCallback? onLater;
  final ThemeData theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSize.spacingL,
        AppSize.spacingL,
        AppSize.spacingL,
        AppSize.spacingXl,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgDarkGray : AppColors.bgWarmLight,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            BackgroundLocationFooterCtas(
              onAllowLocation: onAllowLocation,
              onOpenAppSettings: onOpenAppSettings,
              onLater: onLater,
              theme: theme,
              isDark: isDark,
            ),
            const SizedBox(height: AppSize.spacingL),
            BackgroundLocationFooterPrivacy(theme: theme, isDark: isDark),
          ],
        ),
      ),
    );
  }
}
