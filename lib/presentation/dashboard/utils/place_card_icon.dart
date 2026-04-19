import 'package:flutter/material.dart';
import 'package:i_was_there/domain/places/entities/place.dart';

/// Icon for dashboard place cards; kept out of widget classes per project rules.
IconData placeCardIconFor(Place place) {
  final n = place.name.toLowerCase();
  if (n.contains('gym') || n.contains('fitness')) {
    return Icons.fitness_center;
  }
  if (n.contains('yoga') || n.contains('studio')) {
    return Icons.self_improvement;
  }
  return Icons.apartment;
}
