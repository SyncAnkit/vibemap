import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../models/travel_models.dart';

/// Implements battery-aware Adaptive GPS Polling & Geofence Monitoring:
/// - Low-power polling until within 500m of a tour zone.
/// - High-accuracy GPS (10-15m filter) inside tour zones for 50m-150m geofence triggers.
class LocationGeofenceService {
  StreamSubscription<Position>? _positionSub;
  final Set<String> _triggeredPlaceIds = {};
  bool _isHighAccuracyMode = false;

  void startTourMonitoring({
    required List<WaypointModel> waypoints,
    required void Function(WaypointModel waypoint) onEnterGeofence,
    required void Function(String status) onStatusChanged,
  }) {
    stopTourMonitoring();
    _startStream(
      highAccuracy: false,
      waypoints: waypoints,
      onEnterGeofence: onEnterGeofence,
      onStatusChanged: onStatusChanged,
    );
    onStatusChanged('Tour Active (Low-Power GPS Polling)');
  }

  void _startStream({
    required bool highAccuracy,
    required List<WaypointModel> waypoints,
    required void Function(WaypointModel waypoint) onEnterGeofence,
    required void Function(String status) onStatusChanged,
  }) {
    _isHighAccuracyMode = highAccuracy;
    _positionSub?.cancel();

    final settings = LocationSettings(
      accuracy: highAccuracy ? LocationAccuracy.high : LocationAccuracy.low,
      distanceFilter: highAccuracy ? 12 : 100,
    );

    _positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen((pos) {
      double minDist = double.infinity;

      for (final wp in waypoints) {
        final dist = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          wp.lat,
          wp.lng,
        );
        if (dist < minDist) minDist = dist;

        if (dist <= wp.geofenceRadiusM && !_triggeredPlaceIds.contains(wp.placeId)) {
          _triggeredPlaceIds.add(wp.placeId);
          onEnterGeofence(wp);
        }
      }

      // Adaptive switch at 500m threshold
      if (minDist <= 500 && !_isHighAccuracyMode) {
        onStatusChanged('Tour Active (High-Accuracy Geofence Mode)');
        _startStream(
          highAccuracy: true,
          waypoints: waypoints,
          onEnterGeofence: onEnterGeofence,
          onStatusChanged: onStatusChanged,
        );
      } else if (minDist > 600 && _isHighAccuracyMode) {
        onStatusChanged('Tour Active (Low-Power GPS Polling)');
        _startStream(
          highAccuracy: false,
          waypoints: waypoints,
          onEnterGeofence: onEnterGeofence,
          onStatusChanged: onStatusChanged,
        );
      }
    });
  }

  void stopTourMonitoring() {
    _positionSub?.cancel();
    _positionSub = null;
  }
}
