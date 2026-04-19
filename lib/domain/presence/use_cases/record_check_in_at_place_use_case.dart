import 'package:injectable/injectable.dart';

import '../../../core/constants/geofence_constants.dart';
import '../../../core/util/haversine.dart';
import '../../location/location_service.dart';
import '../../places/repositories/place_repository.dart';
import '../entities/presence.dart';
import '../record_check_in_result.dart';
import 'set_presence_use_case.dart';

/// Records today's presence at [placeId] if the device is within the geofence.
@injectable
class RecordCheckInAtPlaceUseCase {
  RecordCheckInAtPlaceUseCase(
    this._placeRepository,
    this._locationService,
    this._setPresence,
  );

  final PlaceRepository _placeRepository;
  final LocationService _locationService;
  final SetPresenceUseCase _setPresence;

  Future<RecordCheckInResult> call(String placeId) async {
    final place = await _placeRepository.getPlace(placeId);
    if (place == null) return const RecordCheckInPlaceNotFound();

    try {
      final position = await _locationService.getCurrentPosition();
      final dist = haversineMeters(
        position.latitude,
        position.longitude,
        place.latitude,
        place.longitude,
      );
      if (dist > geofenceRadiusMeters) {
        return const RecordCheckInTooFar();
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await _setPresence.call(
        placeId: place.id,
        date: today,
        isPresent: true,
        source: PresenceSource.manual,
        firstDetectedAt: now,
      );
      return const RecordCheckInSuccess();
    } catch (e) {
      return RecordCheckInLocationFailed(e.toString());
    }
  }
}
