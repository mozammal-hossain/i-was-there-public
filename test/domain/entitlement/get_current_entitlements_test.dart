import 'package:flutter_test/flutter_test.dart';
import 'package:i_was_there/domain/entitlement/compute_entitlements.dart';
import 'package:i_was_there/domain/entitlement/entitlement_policy.dart';
import 'package:i_was_there/domain/entitlement/entities/entitlement_snapshot.dart';
import 'package:i_was_there/domain/entitlement/entities/subscription_status.dart';
import 'package:i_was_there/domain/entitlement/entities/subscription_tier.dart';
import 'package:i_was_there/domain/entitlement/repositories/auth_session_repository.dart';
import 'package:i_was_there/domain/entitlement/repositories/background_location_port.dart';
import 'package:i_was_there/domain/entitlement/repositories/google_account_entitlement_port.dart';
import 'package:i_was_there/domain/entitlement/repositories/subscription_repository.dart';
import 'package:i_was_there/domain/entitlement/use_cases/get_current_entitlements.dart';
import 'package:i_was_there/domain/places/entities/place.dart';
import 'package:i_was_there/domain/places/repositories/place_repository.dart';
import 'package:i_was_there/domain/settings/repositories/settings_repository.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 4, 14, 12);

  group('computeEntitlements', () {
    test('free / no sub, 0 places, no bg → can add; no premium features', () {
      final r = computeEntitlements(
        EntitlementInputs(
          snapshot: EntitlementSnapshot.empty,
          placeCount: 0,
          backgroundPermissionGranted: false,
          calendarSyncEnabled: true,
          googleAccountConnected: true,
          isRegisteredForPaid: false,
          now: fixedNow,
        ),
      );

      expect(r.tier, SubscriptionTier.free);
      expect(r.subscriptionStatus, SubscriptionStatus.unknown);
      expect(r.capabilities.canAddPlace, isTrue);
      expect(r.capabilities.canUseBackgroundLocation, isFalse);
      expect(r.capabilities.canUseGoogleCalendarSync, isFalse);
    });

    test('free / no sub, 2 places → cannot add third', () {
      final r = computeEntitlements(
        EntitlementInputs(
          snapshot: EntitlementSnapshot.empty,
          placeCount: 2,
          backgroundPermissionGranted: false,
          calendarSyncEnabled: true,
          googleAccountConnected: true,
          isRegisteredForPaid: false,
          now: fixedNow,
        ),
      );

      expect(r.capabilities.canAddPlace, isFalse);
      expect(r.capabilities.canUseBackgroundLocation, isFalse);
      expect(r.capabilities.canUseGoogleCalendarSync, isFalse);
    });

    test('paid active, 10 places, bg + calendar + Google → all on', () {
      final r = computeEntitlements(
        EntitlementInputs(
          snapshot: EntitlementSnapshot(
            activeUntil: fixedNow.add(const Duration(days: 30)),
            productId: 'test',
          ),
          placeCount: 10,
          backgroundPermissionGranted: true,
          calendarSyncEnabled: true,
          googleAccountConnected: true,
          isRegisteredForPaid: true,
          now: fixedNow,
        ),
      );

      expect(r.tier, SubscriptionTier.paid);
      expect(r.subscriptionStatus, SubscriptionStatus.active);
      expect(r.capabilities.canAddPlace, isTrue);
      expect(r.capabilities.canUseBackgroundLocation, isTrue);
      expect(r.capabilities.canUseGoogleCalendarSync, isTrue);
      expect(computeCanUseBackgroundLocation(r), isTrue);
    });

    test(
      'paid lapsed, 10 places, bg granted → no premium features; '
      'cannot add (free tier + ≥2 places). Phase 6 may revisit >2 places.',
      () {
        final r = computeEntitlements(
          EntitlementInputs(
            snapshot: EntitlementSnapshot(
              activeUntil: fixedNow.subtract(const Duration(days: 1)),
              productId: 'test',
            ),
            placeCount: 10,
            backgroundPermissionGranted: true,
            calendarSyncEnabled: true,
            googleAccountConnected: true,
            isRegisteredForPaid: true,
            now: fixedNow,
          ),
        );

        expect(r.tier, SubscriptionTier.free);
        expect(r.subscriptionStatus, SubscriptionStatus.lapsed);
        expect(r.capabilities.canAddPlace, isFalse);
        expect(r.capabilities.canUseBackgroundLocation, isFalse);
        expect(r.capabilities.canUseGoogleCalendarSync, isFalse);
      },
    );
  });

  group('GetCurrentEntitlements', () {
    test('delegates to computeEntitlements with repository values', () async {
      final sub = FakeSubscriptionRepository()
        ..snapshot = EntitlementSnapshot(
          activeUntil: DateTime.now().add(const Duration(days: 30)),
          productId: 'p',
        );
      final places = FakePlaceCountRepository(3);
      final bg = FakeBackgroundLocationPort()..granted = true;
      final settings = FakeSettingsRepository()..calendarSyncEnabled = true;
      final google = FakeGoogleAccountEntitlementPort()..connected = true;
      final auth = FakeAuthSessionRepository()..registered = true;

      final uc = GetCurrentEntitlements(
        sub,
        places,
        bg,
        settings,
        google,
        auth,
      );

      final r = await uc.call();

      expect(r.tier, SubscriptionTier.paid);
      expect(r.capabilities.canAddPlace, isTrue);
      expect(r.capabilities.canUseGoogleCalendarSync, isTrue);
    });
  });
}

class FakeSubscriptionRepository implements SubscriptionRepository {
  EntitlementSnapshot snapshot = EntitlementSnapshot.empty;

  @override
  Future<EntitlementSnapshot> getSnapshot() async => snapshot;

  @override
  Future<void> saveSnapshot(EntitlementSnapshot snapshot) async {}
}

class FakePlaceCountRepository implements PlaceRepository {
  FakePlaceCountRepository(this.count);

  final int count;

  @override
  Future<int> getPlaceCount() async => count;

  @override
  Future<List<Place>> getPlaces() async => [];

  @override
  Future<Place?> getPlace(String id) async => null;

  @override
  Future<void> addPlace(Place place) async {}

  @override
  Future<void> updatePlace(Place place) async {}

  @override
  Future<void> removePlace(String id) async {}
}

class FakeBackgroundLocationPort implements BackgroundLocationPort {
  bool granted = false;

  @override
  Future<bool> isBackgroundPermissionGranted() async => granted;
}

class FakeSettingsRepository implements SettingsRepository {
  bool calendarSyncEnabled = false;

  @override
  Future<bool> getCalendarSyncEnabled() async => calendarSyncEnabled;

  @override
  Future<String?> getLocaleLanguageCode() async => null;

  @override
  Future<void> setCalendarSyncEnabled(bool enabled) async {}

  @override
  Future<void> setLocaleLanguageCode(String languageCode) async {}

  @override
  Future<DateTime?> getLastSyncTime() async => null;

  @override
  Future<void> setLastSyncTime(DateTime time) async {}
}

class FakeGoogleAccountEntitlementPort implements GoogleAccountEntitlementPort {
  bool connected = false;

  @override
  Future<bool> hasGoogleAccountForCalendar() async => connected;
}

class FakeAuthSessionRepository implements AuthSessionRepository {
  bool registered = false;

  @override
  Future<bool> isRegisteredForPaid() async => registered;
}
