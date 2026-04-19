import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entitlement/repositories/background_location_port.dart';

/// Uses Geolocator permission — data layer only (IMPLEMENTATION_PLAN §5.2).
@LazySingleton(as: BackgroundLocationPort)
class BackgroundLocationPortImpl implements BackgroundLocationPort {
  @override
  Future<bool> isBackgroundPermissionGranted() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always;
  }
}
