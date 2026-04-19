/// OS background location permission — implemented in data (no Flutter in domain).
abstract class BackgroundLocationPort {
  Future<bool> isBackgroundPermissionGranted();
}
