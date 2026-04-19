import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/places/entities/place.dart';
import '../../../domain/presence/record_check_in_result.dart';
import '../../../domain/presence/use_cases/record_check_in_at_place_use_case.dart';
import '../../../domain/sync/pending_calendar_sync_service.dart';
import 'place_check_in_event.dart';
import 'place_check_in_state.dart';

@injectable
class PlaceCheckInBloc extends Bloc<PlaceCheckInEvent, PlaceCheckInState> {
  PlaceCheckInBloc(
    @factoryParam Place place,
    this._recordCheckInAtPlace,
    this._pendingCalendarSync,
  ) : _place = place,
      super(PlaceCheckInDisplay(place)) {
    on<PlaceCheckInConfirmRequested>(_onConfirmRequested);
    on<PlaceCheckInFailureAcknowledged>(_onFailureAcknowledged);
  }

  final Place _place;
  final RecordCheckInAtPlaceUseCase _recordCheckInAtPlace;
  final PendingCalendarSyncService _pendingCalendarSync;

  Future<void> _onConfirmRequested(
    PlaceCheckInConfirmRequested event,
    Emitter<PlaceCheckInState> emit,
  ) async {
    emit(PlaceCheckInDisplay(_place, submitting: true));
    final result = await _recordCheckInAtPlace.call(_place.id);
    emit(PlaceCheckInDisplay(_place, submitting: false));
    switch (result) {
      case RecordCheckInSuccess():
        await _pendingCalendarSync.syncIfNeeded();
        emit(const PlaceCheckInSucceeded());
      default:
        emit(PlaceCheckInFailed(result));
    }
  }

  void _onFailureAcknowledged(
    PlaceCheckInFailureAcknowledged event,
    Emitter<PlaceCheckInState> emit,
  ) {
    emit(PlaceCheckInDisplay(_place));
  }
}
