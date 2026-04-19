import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection.dart';
import '../../core/router/route_args.dart';
import '../../domain/location/use_cases/get_current_location_with_address_use_case.dart';
import '../../domain/location/use_cases/get_location_from_address_use_case.dart';
import '../../domain/location/use_cases/get_location_from_coordinates_use_case.dart';
import '../dashboard/bloc/dashboard_event.dart';
import 'add_edit_place_page.dart';
import 'bloc/add_edit_place_bloc.dart';

/// Add-place route body: foreground location only; no background permission gate.
class AddPlaceFlowPage extends StatelessWidget {
  const AddPlaceFlowPage({super.key, required this.args});

  final AddEditPlaceRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: args.dashboardBloc,
      child: BlocProvider(
        create: (_) => AddEditPlaceBloc(
          getIt<GetCurrentLocationWithAddressUseCase>(),
          getIt<GetLocationFromAddressUseCase>(),
          getIt<GetLocationFromCoordinatesUseCase>(),
        ),
        child: AddEditPlacePage(
          onSave: (place) =>
              args.dashboardBloc.add(DashboardAddRequested(place)),
        ),
      ),
    );
  }
}
