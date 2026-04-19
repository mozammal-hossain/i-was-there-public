import '../../../../domain/places/entities/place.dart';

abstract class DashboardEvent {}

class DashboardLoadRequested extends DashboardEvent {}

class DashboardAddFlowRequested extends DashboardEvent {}

class DashboardAddRequested extends DashboardEvent {
  DashboardAddRequested(this.place);
  final Place place;
}

class DashboardUpdateRequested extends DashboardEvent {
  DashboardUpdateRequested(this.place);
  final Place place;
}

class DashboardRemoveRequested extends DashboardEvent {
  DashboardRemoveRequested(this.id);
  final String id;
}

class DashboardGreetingCheckRequested extends DashboardEvent {}

class DashboardGreetingConfirmed extends DashboardEvent {
  DashboardGreetingConfirmed(this.placeId);
  final String placeId;
}

class DashboardGreetingDismissed extends DashboardEvent {
  DashboardGreetingDismissed(this.placeId);
  final String placeId;
}
