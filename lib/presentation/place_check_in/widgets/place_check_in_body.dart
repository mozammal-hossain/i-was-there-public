import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:i_was_there/core/theme/app_theme.dart';
import 'package:i_was_there/l10n/app_localizations.dart';

import '../bloc/place_check_in_bloc.dart';
import '../bloc/place_check_in_event.dart';
import '../bloc/place_check_in_state.dart';

class PlaceCheckInBody extends StatelessWidget {
  const PlaceCheckInBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<PlaceCheckInBloc, PlaceCheckInState>(
      builder: (context, state) {
        if (state is! PlaceCheckInDisplay) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSize.spacingXl,
            vertical: AppSize.spacingXl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.place.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: AppSize.spacingM3),
              Text(
                l10n.checkInBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B),
                  height: AppSize.lineHeightLoose,
                ),
              ),
              const SizedBox(height: AppSize.spacingXl3),
              SizedBox(
                width: double.infinity,
                height: AppSize.buttonHeight,
                child: FilledButton(
                  onPressed: state.submitting
                      ? null
                      : () => context.read<PlaceCheckInBloc>().add(
                          const PlaceCheckInConfirmRequested(),
                        ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSize.radiusL),
                    ),
                  ),
                  child: state.submitting
                      ? const SizedBox(
                          width: AppSize.iconM,
                          height: AppSize.iconM,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          l10n.checkInConfirmButton,
                          style: const TextStyle(
                            fontSize: AppSize.fontTitle,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
