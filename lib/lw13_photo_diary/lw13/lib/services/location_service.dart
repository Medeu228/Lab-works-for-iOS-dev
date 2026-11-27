import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../models/geo_point.dart';

enum LocationFailure { serviceDisabled, denied, deniedForever, timeout, unknown }

class LocationException implements Exception {
  const LocationException(this.reason, this.message);
  final LocationFailure reason;
  final String message;
}

/// GPS through geolocator. Every "bad" case becomes a LocationException,
/// so the UI can show a message instead of crashing.
class LocationService {
  Future<GeoPoint> getCurrentLocation() async {
    // 1. Is GPS switched on at all?
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException(
        LocationFailure.serviceDisabled,
        'Location services (GPS) are turned off.',
      );
    }

    // 2. Do we have permission? If not - ask (system dialog).
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationException(
          LocationFailure.denied,
          'Location permission denied.',
        );
      }
    }
    if (permission == LocationPermission.deniedForever) {
      // "Don't ask again": the system will not show the dialog anymore
      throw const LocationException(
        LocationFailure.deniedForever,
        'Location is blocked. Enable it in App Settings.',
      );
    }

    // 3. Read the position. LocationSettings(accuracy: high) is the current
    //    form of `desiredAccuracy: LocationAccuracy.high` (that parameter
    //    is deprecated in new geolocator versions).
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 20));

      return GeoPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        altitude: position.altitude,
        accuracy: position.accuracy,
        timestamp: DateTime.now(),
      );
    } on TimeoutException {
      throw const LocationException(
        LocationFailure.timeout,
        'No GPS signal. Try near a window or outside.',
      );
    } catch (e) {
      throw LocationException(LocationFailure.unknown, 'GPS error: $e');
    }
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<void> openAppSettings() => Geolocator.openAppSettings();
}
