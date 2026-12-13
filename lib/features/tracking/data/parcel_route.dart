import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A simulated path whose first and last points are the two warehouses.
final class ParcelRoute {
  const ParcelRoute._(
    this.origin,
    this.destination,
    this.points,
    this.currentIndex,
  );

  /// Validates the mock coordinates before Maps can clamp or wrap them.
  factory ParcelRoute.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'origin': String origin,
          'destination': String destination,
          'points': List<Object?> points,
          'currentIndex': int index,
        }
        when origin.trim().isNotEmpty &&
            destination.trim().isNotEmpty &&
            points.length >= 2 &&
            index >= 0 &&
            index < points.length) {
      return ParcelRoute._(
        origin,
        destination,
        List.unmodifiable(points.map(_point)),
        index,
      );
    }
    throw const FormatException('Invalid parcel route.');
  }

  static LatLng _point(Object? value) => switch (value) {
    [num lat, num lng]
        when lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180 =>
      LatLng(lat.toDouble(), lng.toDouble()),
    _ => throw const FormatException('Invalid route point.'),
  };

  /// Origin warehouse city.
  final String origin;

  /// Destination warehouse city.
  final String destination;

  /// Ordered path between the warehouses.
  final List<LatLng> points;

  /// Position of the parcel along the path.
  final int currentIndex;

  /// Returns the mock representation.
  Map<String, Object> toJson() => {
    'origin': origin,
    'destination': destination,
    'points': [
      for (final p in points) [p.latitude, p.longitude],
    ],
    'currentIndex': currentIndex,
  };
}
