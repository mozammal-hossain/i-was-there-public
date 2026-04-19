/// Outcome of attempting to record check-in at a place from current location.
sealed class RecordCheckInResult {
  const RecordCheckInResult();
}

final class RecordCheckInSuccess extends RecordCheckInResult {
  const RecordCheckInSuccess();
}

final class RecordCheckInTooFar extends RecordCheckInResult {
  const RecordCheckInTooFar();
}

final class RecordCheckInPlaceNotFound extends RecordCheckInResult {
  const RecordCheckInPlaceNotFound();
}

final class RecordCheckInLocationFailed extends RecordCheckInResult {
  const RecordCheckInLocationFailed(this.message);
  final String message;
}
