import 'package:injectable/injectable.dart';

import '../../places/repositories/place_repository.dart';
import '../../settings/repositories/settings_repository.dart';
import '../compute_entitlements.dart';
import '../entities/entitlement_result.dart';
import '../repositories/auth_session_repository.dart';
import '../repositories/background_location_port.dart';
import '../repositories/google_account_entitlement_port.dart';
import '../repositories/subscription_repository.dart';

@injectable
class GetCurrentEntitlements {
  GetCurrentEntitlements(
    this._subscriptionRepository,
    this._placeRepository,
    this._backgroundLocationPort,
    this._settingsRepository,
    this._googleAccountEntitlementPort,
    this._authSessionRepository,
  );

  final SubscriptionRepository _subscriptionRepository;
  final PlaceRepository _placeRepository;
  final BackgroundLocationPort _backgroundLocationPort;
  final SettingsRepository _settingsRepository;
  final GoogleAccountEntitlementPort _googleAccountEntitlementPort;
  final AuthSessionRepository _authSessionRepository;

  Future<EntitlementResult> call() async {
    final snapshot = await _subscriptionRepository.getSnapshot();
    final placeCount = await _placeRepository.getPlaceCount();
    final backgroundPermissionGranted = await _backgroundLocationPort
        .isBackgroundPermissionGranted();
    final calendarSyncEnabled = await _settingsRepository
        .getCalendarSyncEnabled();
    final googleAccountConnected = await _googleAccountEntitlementPort
        .hasGoogleAccountForCalendar();
    final isRegisteredForPaid = await _authSessionRepository
        .isRegisteredForPaid();

    return computeEntitlements(
      EntitlementInputs(
        snapshot: snapshot,
        placeCount: placeCount,
        backgroundPermissionGranted: backgroundPermissionGranted,
        calendarSyncEnabled: calendarSyncEnabled,
        googleAccountConnected: googleAccountConnected,
        isRegisteredForPaid: isRegisteredForPaid,
        now: DateTime.now(),
      ),
    );
  }
}
