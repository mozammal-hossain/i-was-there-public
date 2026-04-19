import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/l10n/app_localizations.dart';
import 'package:i_was_there/presentation/background_location/widgets/background_location_footer.dart';
import 'package:i_was_there/presentation/background_location/widgets/background_location_header.dart';
import 'package:i_was_there/presentation/background_location/widgets/background_location_hero_illustration.dart';
import 'package:i_was_there/presentation/background_location/widgets/background_location_progress.dart';
import 'package:i_was_there/presentation/background_location/widgets/background_location_steps_section.dart';

/// Background location permission guide (HTML: background_location.html). Step 2/3, Open Settings / I'll do this later.
class BackgroundLocationPage extends StatelessWidget {
  const BackgroundLocationPage({
    super.key,
    this.onAllowLocation,
    this.onOpenAppSettings,
    this.onLater,
    this.onBack,
    this.permanentDenial = false,
  });

  final VoidCallback? onAllowLocation;
  final VoidCallback? onOpenAppSettings;
  final VoidCallback? onLater;
  final VoidCallback? onBack;
  final bool permanentDenial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            BackgroundLocationHeader(
              onBack: onBack ?? () => Navigator.of(context).pop(),
              isDark: isDark,
            ),
            BackgroundLocationProgress(isDark: isDark),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSize.spacingL,
                  vertical: AppSize.spacingXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BackgroundLocationHeroIllustration(isDark: isDark),
                    const SizedBox(height: AppSize.spacingXl),
                    Text(
                      AppLocalizations.of(context)!.enableAllowAllTheTime,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: AppSize.spacingM3),
                    Text(
                      AppLocalizations.of(context)!.backgroundLocationBody,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: isDark
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF64748B),
                        height: AppSize.lineHeightLoose,
                      ),
                    ),
                    const SizedBox(height: AppSize.spacingXl3),
                    BackgroundLocationStepsSection(
                      theme: theme,
                      isDark: isDark,
                      permanentDenial: permanentDenial,
                    ),
                  ],
                ),
              ),
            ),
            BackgroundLocationFooter(
              onAllowLocation: onAllowLocation,
              onOpenAppSettings: onOpenAppSettings,
              onLater: onLater,
              theme: theme,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}
