import '../../../domain/places/entities/place.dart';
import '../../../domain/presence/record_check_in_result.dart';

sealed class PlaceCheckInState {
  const PlaceCheckInState();
}

final class PlaceCheckInDisplay extends PlaceCheckInState {
  const PlaceCheckInDisplay(this.place, {this.submitting = false});

  final Place place;
  final bool submitting;
}

final class PlaceCheckInSucceeded extends PlaceCheckInState {
  const PlaceCheckInSucceeded();
}

final class PlaceCheckInFailed extends PlaceCheckInState {
  const PlaceCheckInFailed(this.result);

  final RecordCheckInResult result;
}
