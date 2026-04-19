import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../domain/places/use_cases/get_places_use_case.dart';
import '../domain/presence/use_cases/get_presence_for_month_use_case.dart';
import '../domain/presence/use_cases/get_presences_for_day_use_case.dart';
import '../domain/presence/use_cases/set_presence_use_case.dart';
import '../domain/sync/repositories/sync_repository.dart';
import 'history/bloc/history_bloc.dart';
import 'history/bloc/history_event.dart';
import 'history/bloc/history_state.dart';
import 'history/history_page.dart';
import 'history/utils/history_utils.dart';
import 'history/widgets/history_day_details_section.dart';
import 'manual_attendance/manual_attendance_page.dart';

/// Calendar feature: presence history and manual attendance override.
class CalendarFeature extends StatelessWidget {
  const CalendarFeature({super.key});

  HistoryBloc _createHistoryBloc() {
    return HistoryBloc(
      getPlaces: getIt<GetPlacesUseCase>(),
      getPresenceForMonth: getIt<GetPresenceForMonthUseCase>(),
      getPresencesForDay: getIt<GetPresencesForDayUseCase>(),
      setPresence: getIt<SetPresenceUseCase>(),
      syncRepository: getIt<SyncRepository>(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _createHistoryBloc()..add(HistoryLoadRequested()),
      child: BlocConsumer<HistoryBloc, HistoryState>(
        listenWhen: (prev, curr) => curr.errorMessage != prev.errorMessage,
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
        buildWhen: (prev, curr) =>
            prev.loadingPlaces != curr.loadingPlaces ||
            prev.places != curr.places ||
            prev.presenceByDayPerPlace != curr.presenceByDayPerPlace ||
            prev.presenceByDay != curr.presenceByDay ||
            prev.loadingPresence != curr.loadingPresence ||
            prev.selectedDay != curr.selectedDay ||
            prev.dayPresences != curr.dayPresences ||
            prev.loadingDayDetails != curr.loadingDayDetails ||
            prev.selectedPlaceId != curr.selectedPlaceId,
        builder: (context, state) {
          if (state.loadingPlaces) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return HistoryPage(
            places: state.places,
            viewMonth: state.effectiveViewMonth,
            presenceByDay: state.presenceByDay,
            presenceByDayPerPlace: state.presenceByDayPerPlace,
            loadingPresence: state.loadingPresence,
            selectedDay: state.selectedDay,
            dayPresences: state.dayPresences,
            loadingDayDetails: state.loadingDayDetails,
            selectedPlaceId: state.selectedPlaceId,
            onFilterChanged: (placeId) =>
                context.read<HistoryBloc>().add(HistoryFilterChanged(placeId)),
            onMonthChanged: (month) =>
                context.read<HistoryBloc>().add(HistoryMonthChanged(month)),
            onDaySelected: (day) {
              context.read<HistoryBloc>().add(HistoryDaySelected(day));
              if (day != null) _showDayDetailsSheet(context);
            },
            onDayEdit: (date) => _openManualAttendance(context, date),
            onAddManual: () => _openManualAttendance(context),
          );
        },
      ),
    );
  }

  void _showDayDetailsSheet(BuildContext context) {
    final outerContext = context;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final historyBloc = context.read<HistoryBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return BlocProvider.value(
          value: historyBloc,
          child: BlocBuilder<HistoryBloc, HistoryState>(
          buildWhen: (prev, curr) =>
              prev.selectedDay != curr.selectedDay ||
              prev.dayPresences != curr.dayPresences ||
              prev.loadingDayDetails != curr.loadingDayDetails,
          builder: (context, state) {
            final selectedDay = state.selectedDay;
            final viewMonth = state.effectiveViewMonth;
            return DraggableScrollableSheet(
              initialChildSize: 0.5,
              minChildSize: 0.25,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(AppSize.spacingL),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text(AppLocalizations.of(context)!.cancel),
                          ),
                          if (selectedDay != null)
                            TextButton(
                              onPressed: () {
                                final date = DateTime(
                                  viewMonth.year,
                                  viewMonth.month,
                                  selectedDay,
                                );
                                Navigator.of(ctx).pop();
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  if (outerContext.mounted) {
                                    _openManualAttendance(outerContext, date);
                                  }
                                });
                              },
                              child: Text(
                                AppLocalizations.of(context)!.enterPlaceName,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSize.spacingM),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: selectedDay == null
                              ? const SizedBox.shrink()
                              : HistoryDayDetailsSection(
                                  viewMonth: viewMonth,
                                  selectedDay: selectedDay,
                                  dayPresences: state.dayPresences,
                                  loadingDayDetails: state.loadingDayDetails,
                                  places: state.places,
                                  theme: theme,
                                  isDark: isDark,
                                  monthName: historyMonthName(
                                    viewMonth,
                                    context,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      );
      },
    ).then((_) {
      if (outerContext.mounted) {
        historyBloc.add(HistoryDaySelected(null));
      }
    });
  }

  void _openManualAttendance(BuildContext context, [DateTime? forcedDate]) {
    final historyBloc = context.read<HistoryBloc>();
    final state = historyBloc.state;
    final effectiveMonth = state.effectiveViewMonth;
    final initialDate =
        forcedDate ??
        (state.selectedDay != null
            ? DateTime(
                effectiveMonth.year,
                effectiveMonth.month,
                state.selectedDay!,
              )
            : DateTime.now());
    final initialPresenceByPlaceId =
        state.selectedDay != null || forcedDate != null
        ? {
            for (final p in state.places)
              p.id: state.dayPresences.any(
                (d) => d.placeId == p.id && d.isPresent,
              ),
          }
        : null;
    final getPresencesForDay = getIt<GetPresencesForDayUseCase>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ManualAttendancePage(
        places: state.places,
        initialDate: initialDate,
        initialPresenceByPlaceId: initialPresenceByPlaceId,
        getPresenceForDate: (date) async {
          final list = await getPresencesForDay.call(date);
          return {
            for (final p in state.places)
              p.id: list.any((e) => e.placeId == p.id && e.isPresent),
          };
        },
        onApply: (date, presence) async {
          historyBloc.add(HistoryManualPresenceApplied(date, presence));
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(ctx)!.manualPresenceUpdated,
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
