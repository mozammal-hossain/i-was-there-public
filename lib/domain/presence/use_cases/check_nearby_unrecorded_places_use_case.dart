import 'package:injectable/injectable.dart';

import '../../../core/constants/geofence_constants.dart';
import '../../../core/util/haversine.dart';
import '../../location/location_service.dart';
import '../../places/entities/place.dart';
import '../../places/repositories/place_repository.dart';
import '../repositories/presence_repository.dart';

/// Returns saved places within the geofence that do not have [isPresent] true for today.
@injectable
class CheckNearbyUnrecordedPlacesUseCase {
  CheckNearbyUnrecordedPlacesUseCase(
    this._placeRepository,
    this._presenceRepository,
    this._locationService,
  );

  final PlaceRepository _placeRepository;
  final PresenceRepository _presenceRepository;
  final LocationService _locationService;

  Future<List<Place>> call() async {
    final places = await _placeRepository.getPlaces();
    if (places.isEmpty) return [];

    final position = await _locationService.getCurrentPosition();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final presences = await _presenceRepository.getPresencesForDay(today);
    final presentPlaceIds = {
      for (final p in presences)
        if (p.isPresent) p.placeId,
    };

    final nearby = <({Place place, double dist})>[];
    for (final place in places) {
      if (presentPlaceIds.contains(place.id)) continue;
      final dist = haversineMeters(
        position.latitude,
        position.longitude,
        place.latitude,
        place.longitude,
      );
      if (dist <= geofenceRadiusMeters) {
        nearby.add((place: place, dist: dist));
      }
    }
    nearby.sort((a, b) => a.dist.compareTo(b.dist));
    return nearby.map((e) => e.place).toList();
  }
}
