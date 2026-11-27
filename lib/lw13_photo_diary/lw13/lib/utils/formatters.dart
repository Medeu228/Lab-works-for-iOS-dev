String _two(int n) => n.toString().padLeft(2, '0');

/// 2026-11-24 14:30:15
String formatDateTime(DateTime d) =>
    '${d.year}-${_two(d.month)}-${_two(d.day)} '
    '${_two(d.hour)}:${_two(d.minute)}:${_two(d.second)}';

/// 43.238949, 76.889709 -> "43.2389° N, 76.8897° E"
String formatCoordinates(double lat, double lng) {
  final ns = lat >= 0 ? 'N' : 'S';
  final ew = lng >= 0 ? 'E' : 'W';
  return '${lat.abs().toStringAsFixed(4)}° $ns, '
      '${lng.abs().toStringAsFixed(4)}° $ew';
}
