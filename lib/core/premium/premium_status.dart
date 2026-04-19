import 'package:injectable/injectable.dart';

/// Background location checks are premium-only. This stub is used from the main
/// isolate via [PremiumStatus]. The background Workmanager isolate must call
/// [backgroundLocationPremiumEnabled] directly (no getIt there).
bool backgroundLocationPremiumEnabled() => false;

@lazySingleton
class PremiumStatus {
  bool get isPremium => backgroundLocationPremiumEnabled();
}
