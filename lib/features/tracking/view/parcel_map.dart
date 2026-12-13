import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/parcel_route.dart';

/// The native map fills the remaining space above the info card.
class ParcelMap extends StatelessWidget {
  /// Draws the path and marks the current simulated position.
  const ParcelMap(this.route, {super.key});

  /// Validated warehouse path.
  final ParcelRoute route;

  /// Includes bends in the path as well as both warehouses.
  LatLngBounds get bounds {
    final latitudes = route.points.map((p) => p.latitude);
    final longitudes = route.points.map((p) => p.longitude);
    return LatLngBounds(
      southwest: LatLng(
        latitudes.reduce(math.min),
        longitudes.reduce(math.min),
      ),
      northeast: LatLng(
        latitudes.reduce(math.max),
        longitudes.reduce(math.max),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = route.points[route.currentIndex];
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: current, zoom: 12),
      onMapCreated: (controller) =>
          controller.moveCamera(CameraUpdate.newLatLngBounds(bounds, 48)),
      markers: {Marker(markerId: const MarkerId('parcel'), position: current)},
      polylines: {
        Polyline(
          polylineId: const PolylineId('route'),
          points: route.points,
          color: Theme.of(context).colorScheme.primary,
          width: 6,
        ),
      },
      mapToolbarEnabled: false,
      myLocationButtonEnabled: false,
    );
  }
}
