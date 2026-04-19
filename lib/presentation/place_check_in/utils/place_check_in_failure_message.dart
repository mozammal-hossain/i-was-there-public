import 'package:i_was_there/domain/presence/record_check_in_result.dart';
import 'package:i_was_there/l10n/app_localizations.dart';

String placeCheckInFailureMessage(
  RecordCheckInResult result,
  AppLocalizations l10n,
) {
  return switch (result) {
    RecordCheckInTooFar() => l10n.checkInTooFar,
    RecordCheckInPlaceNotFound() => l10n.checkInPlaceNotFound,
    RecordCheckInLocationFailed(:final message) => l10n.checkInLocationError(
      message,
    ),
    RecordCheckInSuccess() => '',
  };
}
