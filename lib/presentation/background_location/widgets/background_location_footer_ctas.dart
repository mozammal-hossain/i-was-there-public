import 'package:flutter/material.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/l10n/app_localizations.dart';

class BackgroundLocationFooterCtas extends StatelessWidget {
  const BackgroundLocationFooterCtas({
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: AppSize.buttonHeight,
          child: FilledButton.icon(
            onPressed:
                onAllowLocation ??
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.openingSystemSettings)),
                  );
                },
            icon: const Icon(Icons.my_location, size: AppSize.iconM),
            label: Text(
              l10n.allowLocationAccess,
              style: TextStyle(
                fontSize: AppSize.fontTitle,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSize.radiusL),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSize.spacingM2),
        TextButton(
          onPressed:
              onOpenAppSettings ??
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.openingSystemSettings)),
                );
              },
          child: Text(
            l10n.openAppSettings,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: AppSize.spacingM2),
        TextButton(
          onPressed: onLater ?? () => Navigator.of(context).pop(),
          child: Text(
            l10n.illDoThisLater,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
