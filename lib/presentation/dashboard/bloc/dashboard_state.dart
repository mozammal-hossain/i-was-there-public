import '../../../../domain/places/entities/place.dart';

enum DashboardAddPlaceGate { idle, allowed, blocked }

class DashboardState {
  const DashboardState({
    this.places = const [],
    this.isLoading = false,
    this.errorMessage,
    this.pendingGreetingPlaces = const [],
    this.addPlaceGate = DashboardAddPlaceGate.idle,
    this.addPlaceGateActionId = 0,
  });

  final List<Place> places;
  final bool isLoading;
  final String? errorMessage;
  final List<Place> pendingGreetingPlaces;
  final DashboardAddPlaceGate addPlaceGate;
  final int addPlaceGateActionId;

  bool get hasPlaces => places.isNotEmpty;

  DashboardState copyWith({
    List<Place>? places,
    bool? isLoading,
    String? errorMessage,
    List<Place>? pendingGreetingPlaces,
    DashboardAddPlaceGate? addPlaceGate,
    int? addPlaceGateActionId,
  }) {
    return DashboardState(
      places: places ?? this.places,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      pendingGreetingPlaces:
          pendingGreetingPlaces ?? this.pendingGreetingPlaces,
      addPlaceGate: addPlaceGate ?? this.addPlaceGate,
      addPlaceGateActionId: addPlaceGateActionId ?? this.addPlaceGateActionId,
    );
  }
}
