import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../dashboard/bloc/dashboard_bloc.dart';
import '../dashboard/bloc/dashboard_event.dart';
import 'bloc/place_check_in_bloc.dart';
import 'bloc/place_check_in_event.dart';
import 'bloc/place_check_in_state.dart';
import 'utils/place_check_in_failure_message.dart';
import 'widgets/place_check_in_body.dart';

class PlaceCheckInPage extends StatelessWidget {
  const PlaceCheckInPage({super.key, required this.onEditPlace});

  final VoidCallback onEditPlace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<PlaceCheckInBloc, PlaceCheckInState>(
      listener: (context, state) {
        if (state is PlaceCheckInSucceeded) {
          context.read<DashboardBloc>().add(DashboardLoadRequested());
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.checkInSuccessSnackbar)));
          context.pop();
        }
        if (state is PlaceCheckInFailed) {
          final msg = placeCheckInFailureMessage(state.result, l10n);
          if (msg.isNotEmpty) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(msg)));
          }
          context.read<PlaceCheckInBloc>().add(
            const PlaceCheckInFailureAcknowledged(),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.checkInTitle),
            actions: [
              TextButton(
                onPressed: onEditPlace,
                child: Text(
                  l10n.checkInEditPlace,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isDark ? const Color(0xFF94A3B8) : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          body: const SingleChildScrollView(child: PlaceCheckInBody()),
        );
      },
    );
  }
}
