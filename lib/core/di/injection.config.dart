// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../data/database/app_database.dart' as _i160;
import '../../data/entitlement/repositories/auth_session_repository_impl.dart'
    as _i336;
import '../../data/entitlement/repositories/background_location_port_impl.dart'
    as _i645;
import '../../data/entitlement/repositories/google_account_entitlement_port_impl.dart'
    as _i839;
import '../../data/entitlement/repositories/subscription_repository_impl.dart'
    as _i608;
import '../../data/location/geocoding_service_impl.dart' as _i362;
import '../../data/location/location_service_impl.dart' as _i420;
import '../../data/places/repositories/place_repository_impl.dart' as _i587;
import '../../data/presence/repositories/presence_repository_impl.dart'
    as _i738;
import '../../data/settings/repositories/settings_repository_impl.dart'
    as _i527;
import '../../data/sync/google_auth_service_impl.dart' as _i980;
import '../../data/sync/sync_client.dart' as _i6;
import '../../data/sync/sync_scheduler.dart' as _i583;
import '../../domain/entitlement/repositories/auth_session_repository.dart'
    as _i55;
import '../../domain/entitlement/repositories/background_location_port.dart'
    as _i1;
import '../../domain/entitlement/repositories/google_account_entitlement_port.dart'
    as _i861;
import '../../domain/entitlement/repositories/subscription_repository.dart'
    as _i813;
import '../../domain/entitlement/use_cases/get_current_entitlements.dart'
    as _i462;
import '../../domain/location/geocoding_service.dart' as _i139;
import '../../domain/location/location_service.dart' as _i192;
import '../../domain/location/use_cases/get_current_location_with_address_use_case.dart'
    as _i687;
import '../../domain/location/use_cases/get_location_from_address_use_case.dart'
    as _i1035;
import '../../domain/location/use_cases/get_location_from_coordinates_use_case.dart'
    as _i648;
import '../../domain/places/entities/place.dart' as _i917;
import '../../domain/places/repositories/place_repository.dart' as _i267;
import '../../domain/places/use_cases/add_place_use_case.dart' as _i662;
import '../../domain/places/use_cases/get_places_use_case.dart' as _i439;
import '../../domain/places/use_cases/remove_place_use_case.dart' as _i550;
import '../../domain/places/use_cases/update_place_use_case.dart' as _i283;
import '../../domain/presence/repositories/presence_repository.dart' as _i313;
import '../../domain/presence/use_cases/check_nearby_unrecorded_places_use_case.dart'
    as _i485;
import '../../domain/presence/use_cases/get_aggregated_presence_use_case.dart'
    as _i379;
import '../../domain/presence/use_cases/get_presence_for_month_use_case.dart'
    as _i629;
import '../../domain/presence/use_cases/get_presences_for_day_use_case.dart'
    as _i374;
import '../../domain/presence/use_cases/record_check_in_at_place_use_case.dart'
    as _i521;
import '../../domain/presence/use_cases/set_presence_use_case.dart' as _i792;
import '../../domain/settings/repositories/settings_repository.dart' as _i647;
import '../../domain/settings/use_cases/get_calendar_sync_enabled_use_case.dart'
    as _i41;
import '../../domain/settings/use_cases/get_last_sync_time_use_case.dart'
    as _i619;
import '../../domain/settings/use_cases/set_calendar_sync_enabled_use_case.dart'
    as _i410;
import '../../domain/settings/use_cases/set_last_sync_time_use_case.dart'
    as _i109;
import '../../domain/sync/calendar_sync_service.dart' as _i576;
import '../../domain/sync/google_auth_service.dart' as _i110;
import '../../domain/sync/pending_calendar_sync_service.dart' as _i206;
import '../../domain/sync/repositories/sync_repository.dart' as _i669;
import '../../domain/sync/use_cases/add_event_to_calendar_use_case.dart'
    as _i140;
import '../../domain/sync/use_cases/delete_calendar_event_use_case.dart'
    as _i846;
import '../../domain/sync/use_cases/get_google_account_use_case.dart' as _i784;
import '../../domain/sync/use_cases/sign_in_with_google_use_case.dart' as _i807;
import '../../domain/sync/use_cases/sign_out_google_use_case.dart' as _i194;
import '../../domain/sync/use_cases/sync_pending_to_google_use_case.dart'
    as _i910;
import '../../presentation/place_check_in/bloc/place_check_in_bloc.dart'
    as _i248;
import '../data/google_calendar/google_calendar_service.dart' as _i176;
import '../force_update/force_update_service.dart' as _i378;
import '../locale/app_locale_service.dart' as _i700;
import '../premium/premium_status.dart' as _i542;
import '../sync/sync_lock.dart' as _i494;
import '../url_launcher/url_launcher_service.dart' as _i491;
import 'app_module.dart' as _i460;
import 'network_module.dart' as _i567;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    final networkModule = _$NetworkModule();
    gh.lazySingleton<_i160.AppDatabase>(() => appModule.appDatabase);
    gh.lazySingleton<_i378.ForceUpdateService>(
      () => _i378.ForceUpdateService(),
    );
    gh.lazySingleton<_i542.PremiumStatus>(() => _i542.PremiumStatus());
    gh.lazySingleton<_i494.SyncLock>(() => _i494.SyncLock());
    gh.lazySingleton<_i491.UrlLauncherService>(
      () => _i491.UrlLauncherService(),
    );
    gh.lazySingleton<_i1.BackgroundLocationPort>(
      () => _i645.BackgroundLocationPortImpl(),
    );
    gh.lazySingleton<_i110.GoogleAuthService>(
      () => _i980.GoogleAuthServiceImpl(),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.provideDio(gh<_i110.GoogleAuthService>()),
    );
    gh.factory<_i784.GetGoogleAccountUseCase>(
      () => _i784.GetGoogleAccountUseCase(gh<_i110.GoogleAuthService>()),
    );
    gh.factory<_i807.SignInWithGoogleUseCase>(
      () => _i807.SignInWithGoogleUseCase(gh<_i110.GoogleAuthService>()),
    );
    gh.factory<_i194.SignOutGoogleUseCase>(
      () => _i194.SignOutGoogleUseCase(gh<_i110.GoogleAuthService>()),
    );
    gh.lazySingleton<_i176.GoogleCalendarService>(
      () => _i176.GoogleCalendarService(gh<_i110.GoogleAuthService>()),
    );
    gh.lazySingleton<_i139.GeocodingService>(
      () => _i362.GeocodingServiceImpl(),
    );
    gh.lazySingleton<_i192.LocationService>(() => _i420.LocationServiceImpl());
    gh.lazySingleton<_i55.AuthSessionRepository>(
      () => _i336.AuthSessionRepositoryImpl(),
    );
    gh.lazySingleton<_i576.CalendarSyncService>(
      () => _i6.SyncClient(gh<_i361.Dio>()),
    );
    gh.factory<_i1035.GetLocationFromAddressUseCase>(
      () => _i1035.GetLocationFromAddressUseCase(gh<_i139.GeocodingService>()),
    );
    gh.factory<_i648.GetLocationFromCoordinatesUseCase>(
      () =>
          _i648.GetLocationFromCoordinatesUseCase(gh<_i139.GeocodingService>()),
    );
    gh.lazySingleton<_i813.SubscriptionRepository>(
      () => _i608.SubscriptionRepositoryImpl(gh<_i160.AppDatabase>()),
    );
    gh.factory<_i140.AddEventToCalendarUseCase>(
      () => _i140.AddEventToCalendarUseCase(gh<_i176.GoogleCalendarService>()),
    );
    gh.lazySingleton<_i669.SyncRepository>(
      () => appModule.provideSyncRepository(gh<_i160.AppDatabase>()),
    );
    gh.lazySingleton<_i647.SettingsRepository>(
      () => _i527.SettingsRepositoryImpl(gh<_i160.AppDatabase>()),
    );
    gh.factory<_i846.DeleteCalendarEventUseCase>(
      () => _i846.DeleteCalendarEventUseCase(
        gh<_i669.SyncRepository>(),
        gh<_i576.CalendarSyncService>(),
      ),
    );
    gh.lazySingleton<_i267.PlaceRepository>(
      () => _i587.PlaceRepositoryImpl(gh<_i160.AppDatabase>()),
    );
    gh.lazySingleton<_i313.PresenceRepository>(
      () => _i738.PresenceRepositoryImpl(gh<_i160.AppDatabase>()),
    );
    gh.factory<_i379.GetAggregatedPresenceUseCase>(
      () => _i379.GetAggregatedPresenceUseCase(gh<_i313.PresenceRepository>()),
    );
    gh.factory<_i629.GetPresenceForMonthUseCase>(
      () => _i629.GetPresenceForMonthUseCase(gh<_i313.PresenceRepository>()),
    );
    gh.factory<_i374.GetPresencesForDayUseCase>(
      () => _i374.GetPresencesForDayUseCase(gh<_i313.PresenceRepository>()),
    );
    gh.lazySingleton<_i700.AppLocaleService>(
      () => _i700.AppLocaleService(gh<_i647.SettingsRepository>()),
    );
    gh.factory<_i41.GetCalendarSyncEnabledUseCase>(
      () => _i41.GetCalendarSyncEnabledUseCase(gh<_i647.SettingsRepository>()),
    );
    gh.factory<_i619.GetLastSyncTimeUseCase>(
      () => _i619.GetLastSyncTimeUseCase(gh<_i647.SettingsRepository>()),
    );
    gh.factory<_i410.SetCalendarSyncEnabledUseCase>(
      () => _i410.SetCalendarSyncEnabledUseCase(gh<_i647.SettingsRepository>()),
    );
    gh.factory<_i109.SetLastSyncTimeUseCase>(
      () => _i109.SetLastSyncTimeUseCase(gh<_i647.SettingsRepository>()),
    );
    gh.factory<_i687.GetCurrentLocationWithAddressUseCase>(
      () => _i687.GetCurrentLocationWithAddressUseCase(
        gh<_i192.LocationService>(),
        gh<_i139.GeocodingService>(),
      ),
    );
    gh.lazySingleton<_i861.GoogleAccountEntitlementPort>(
      () =>
          _i839.GoogleAccountEntitlementPortImpl(gh<_i110.GoogleAuthService>()),
    );
    gh.factory<_i792.SetPresenceUseCase>(
      () => _i792.SetPresenceUseCase(
        gh<_i313.PresenceRepository>(),
        gh<_i846.DeleteCalendarEventUseCase>(),
      ),
    );
    gh.factory<_i910.SyncPendingToGoogleUseCase>(
      () => _i910.SyncPendingToGoogleUseCase(
        gh<_i669.SyncRepository>(),
        gh<_i576.CalendarSyncService>(),
        gh<_i494.SyncLock>(),
      ),
    );
    gh.factory<_i521.RecordCheckInAtPlaceUseCase>(
      () => _i521.RecordCheckInAtPlaceUseCase(
        gh<_i267.PlaceRepository>(),
        gh<_i192.LocationService>(),
        gh<_i792.SetPresenceUseCase>(),
      ),
    );
    gh.factory<_i485.CheckNearbyUnrecordedPlacesUseCase>(
      () => _i485.CheckNearbyUnrecordedPlacesUseCase(
        gh<_i267.PlaceRepository>(),
        gh<_i313.PresenceRepository>(),
        gh<_i192.LocationService>(),
      ),
    );
    gh.factory<_i662.AddPlaceUseCase>(
      () => _i662.AddPlaceUseCase(gh<_i267.PlaceRepository>()),
    );
    gh.factory<_i439.GetPlacesUseCase>(
      () => _i439.GetPlacesUseCase(gh<_i267.PlaceRepository>()),
    );
    gh.factory<_i550.RemovePlaceUseCase>(
      () => _i550.RemovePlaceUseCase(gh<_i267.PlaceRepository>()),
    );
    gh.factory<_i283.UpdatePlaceUseCase>(
      () => _i283.UpdatePlaceUseCase(gh<_i267.PlaceRepository>()),
    );
    gh.factory<_i462.GetCurrentEntitlements>(
      () => _i462.GetCurrentEntitlements(
        gh<_i813.SubscriptionRepository>(),
        gh<_i267.PlaceRepository>(),
        gh<_i1.BackgroundLocationPort>(),
        gh<_i647.SettingsRepository>(),
        gh<_i861.GoogleAccountEntitlementPort>(),
        gh<_i55.AuthSessionRepository>(),
      ),
    );
    gh.lazySingleton<_i206.PendingCalendarSyncService>(
      () => _i583.SyncScheduler(
        gh<_i647.SettingsRepository>(),
        gh<_i110.GoogleAuthService>(),
        gh<_i910.SyncPendingToGoogleUseCase>(),
      ),
    );
    gh.factoryParam<_i248.PlaceCheckInBloc, _i917.Place, dynamic>(
      (place, _) => _i248.PlaceCheckInBloc(
        place,
        gh<_i521.RecordCheckInAtPlaceUseCase>(),
        gh<_i206.PendingCalendarSyncService>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i460.AppModule {}

class _$NetworkModule extends _i567.NetworkModule {}
