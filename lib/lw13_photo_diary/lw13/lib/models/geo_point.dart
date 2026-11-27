/// GPS reading shown under the photo before the entry is saved.
/// (A small own class, so the UI does not depend on geolocator types.)
class GeoPoint {
  final double latitude;
  final double longitude;
  final double altitude;
  final double accuracy;
  final DateTime timestamp;

  const GeoPoint({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.accuracy,
    required this.timestamp,
  });
}
