import 'package:flutter/material.dart';

import '../models/geo_point.dart';
import '../utils/formatters.dart';

/// Shows a spinner while waiting for a GPS lock, then the coordinates.
class LocationCard extends StatelessWidget {
  const LocationCard({super.key, required this.point, required this.isLoading});

  final GeoPoint? point;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final p = point;
    final Widget content;

    if (isLoading) {
      content = const Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          SizedBox(width: 16),
          Text('Getting GPS lock...'),
        ],
      );
    } else if (p == null) {
      content = const Row(
        children: [
          Icon(Icons.location_searching),
          SizedBox(width: 16),
          Expanded(child: Text('No location yet. Tap "Fetch GPS".')),
        ],
      );
    } else {
      content = Column(
        children: [
          _InfoRow(Icons.place, 'Latitude', p.latitude.toStringAsFixed(6)),
          _InfoRow(Icons.place, 'Longitude', p.longitude.toStringAsFixed(6)),
          _InfoRow(
            Icons.terrain,
            'Altitude',
            '${p.altitude.toStringAsFixed(1)} m',
          ),
          _InfoRow(
            Icons.gps_fixed,
            'Accuracy',
            '± ${p.accuracy.toStringAsFixed(1)} m',
          ),
          _InfoRow(Icons.schedule, 'Timestamp', formatDateTime(p.timestamp)),
        ],
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(padding: const EdgeInsets.all(16), child: content),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 10),
          SizedBox(width: 90, child: Text('$label:')),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
