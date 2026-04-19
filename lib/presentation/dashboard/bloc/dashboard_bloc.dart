import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entitlement/use_cases/get_current_entitlements.dart';
import '../../../../domain/places/use_cases/add_place_use_case.dart';
import '../../../../domain/places/use_cases/get_places_use_case.dart';
import '../../../../domain/places/use_cases/remove_place_use_case.dart';
import '../../../../domain/places/use_cases/update_place_use_case.dart';
import '../../../../domain/presence/entities/presence.dart';
import '../../../../domain/presence/use_cases/check_nearby_unrecorded_places_use_case.dart';
import '../../../../domain/presence/use_cases/set_presence_use_case.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({
    required GetPlacesUseCase getPlaces,
    required AddPlaceUseCase addPlace,
    required GetCurrentEntitlements getCurrentEntitlements,
    required UpdatePlaceUseCase updatePlace,
    required RemovePlaceUseCase removePlace,
    required CheckNearbyUnrecordedPlacesUseCase checkNearbyUnrecordedPlaces,
    required SetPresenceUseCase setPresence,
  }) : _getPlaces = getPlaces,
       _addPlace = addPlace,
       _getCurrentEntitlements = getCurrentEntitlements,
       _updatePlace = updatePlace,
       _removePlace = removePlace,
       _checkNearbyUnrecordedPlaces = checkNearbyUnrecordedPlaces,
       _setPresence = setPresence,
       super(const DashboardState()) {
    on<DashboardLoadRequested>(_onLoad);
    on<DashboardAddFlowRequested>(_onAddFlowRequested);
    on<DashboardAddRequested>(_onAdd);
    on<DashboardUpdateRequested>(_onUpdate);
    on<DashboardRemoveRequested>(_onRemove);
    on<DashboardGreetingCheckRequested>(_onGreetingCheck);
    on<DashboardGreetingConfirmed>(_onGreetingConfirmed);
    on<DashboardGreetingDismissed>(_onGreetingDismissed);
  }

  final GetPlacesUseCase _getPlaces;
  final AddPlaceUseCase _addPlace;
  final GetCurrentEntitlements _getCurrentEntitlements;
  final UpdatePlaceUseCase _updatePlace;
  final RemovePlaceUseCase _removePlace;
  final CheckNearbyUnrecordedPlacesUseCase _checkNearbyUnrecordedPlaces;
  final SetPresenceUseCase _setPresence;

  Future<void> _onLoad(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final places = await _getPlaces.call();
      emit(state.copyWith(places: places, errorMessage: null));
    } catch (e, _) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onAdd(
    DashboardAddRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await _addPlace.call(event.place);
      final places = await _getPlaces.call();
      emit(state.copyWith(places: places, errorMessage: null));
    } catch (e, _) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onAddFlowRequested(
    DashboardAddFlowRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final entitlements = await _getCurrentEntitlements.call();
      final gate = entitlements.capabilities.canAddPlace
          ? DashboardAddPlaceGate.allowed
          : DashboardAddPlaceGate.blocked;
      emit(
        state.copyWith(
          addPlaceGate: gate,
          addPlaceGateActionId: state.addPlaceGateActionId + 1,
          errorMessage: null,
        ),
      );
    } catch (e, _) {
      emit(
        state.copyWith(
          addPlaceGate: DashboardAddPlaceGate.allowed,
          addPlaceGateActionId: state.addPlaceGateActionId + 1,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdate(
    DashboardUpdateRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await _updatePlace.call(event.place);
      final places = await _getPlaces.call();
      emit(state.copyWith(places: places, errorMessage: null));
    } catch (e, _) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onRemove(
    DashboardRemoveRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await _removePlace.call(event.id);
      final places = await _getPlaces.call();
      emit(state.copyWith(places: places, errorMessage: null));
    } catch (e, _) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onGreetingCheck(
    DashboardGreetingCheckRequested event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final nearby = await _checkNearbyUnrecordedPlaces.call();
      emit(state.copyWith(pendingGreetingPlaces: nearby, errorMessage: null));
    } catch (_) {
      emit(state.copyWith(pendingGreetingPlaces: const [], errorMessage: null));
    }
  }

  Future<void> _onGreetingConfirmed(
    DashboardGreetingConfirmed event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await _setPresence.call(
        placeId: event.placeId,
        date: today,
        isPresent: true,
        source: PresenceSource.auto,
        firstDetectedAt: now,
      );
      final places = await _getPlaces.call();
      final remaining = state.pendingGreetingPlaces
          .where((p) => p.id != event.placeId)
          .toList();
      emit(
        state.copyWith(
          places: places,
          pendingGreetingPlaces: remaining,
          errorMessage: null,
        ),
      );
    } catch (e, _) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onGreetingDismissed(
    DashboardGreetingDismissed event,
    Emitter<DashboardState> emit,
  ) async {
    final remaining = state.pendingGreetingPlaces
        .where((p) => p.id != event.placeId)
        .toList();
    emit(state.copyWith(pendingGreetingPlaces: remaining, errorMessage: null));
  }
}
