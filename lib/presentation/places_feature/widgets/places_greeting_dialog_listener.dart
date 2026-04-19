import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quickalert/quickalert.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../dashboard/bloc/dashboard_event.dart';
import '../../dashboard/bloc/dashboard_state.dart';

Future<void> _presentGreetingDialog(
  BuildContext context,
  DashboardState state,
) async {
  if (state.pendingGreetingPlaces.isEmpty) return;
  final place = state.pendingGreetingPlaces.first;
  final bloc = context.read<DashboardBloc>();
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;

  var confirmed = false;
  await QuickAlert.show(
    context: context,
    type: QuickAlertType.success,
    title: l10n.greetingTitle,
    text: l10n.greetingMessage(place.name),
    confirmBtnText: l10n.ok,
    barrierDismissible: true,
    borderRadius: AppSize.radiusXl,
    backgroundColor: scheme.surface,
    headerBackgroundColor: scheme.surface,
    titleColor: scheme.onSurface,
    textColor: scheme.onSurface,
    confirmBtnColor: scheme.primary,
    confirmBtnTextStyle: theme.textTheme.labelLarge?.copyWith(
      color: scheme.onPrimary,
      fontWeight: FontWeight.w600,
    ),
    onConfirmBtnTap: () {
      confirmed = true;
      Navigator.of(context, rootNavigator: true).pop();
    },
  );
  if (!context.mounted) return;
  if (confirmed) {
    bloc.add(DashboardGreetingConfirmed(place.id));
  } else {
    bloc.add(DashboardGreetingDismissed(place.id));
  }
}

/// SnackBar errors + sequential arrival [QuickAlert] success dialogs for pending places.
class PlacesGreetingDialogListener extends StatelessWidget {
  const PlacesGreetingDialogListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DashboardBloc, DashboardState>(
          listenWhen: (prev, curr) => curr.errorMessage != null,
          listener: (context, state) {
            if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        BlocListener<DashboardBloc, DashboardState>(
          listenWhen: (prev, curr) =>
              prev.pendingGreetingPlaces != curr.pendingGreetingPlaces &&
              curr.pendingGreetingPlaces.isNotEmpty,
          listener: (context, state) {
            unawaited(_presentGreetingDialog(context, state));
          },
        ),
      ],
      child: child,
    );
  }
}
