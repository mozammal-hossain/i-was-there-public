abstract class PlaceCheckInEvent {
  const PlaceCheckInEvent();
}

class PlaceCheckInConfirmRequested extends PlaceCheckInEvent {
  const PlaceCheckInConfirmRequested();
}

class PlaceCheckInFailureAcknowledged extends PlaceCheckInEvent {
  const PlaceCheckInFailureAcknowledged();
}
