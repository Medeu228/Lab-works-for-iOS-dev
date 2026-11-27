// Replaces the default counter test from `flutter create`.
// Works when the project is named lw13 (flutter create lw13).
// Camera and GPS need a real device, so only pure logic is tested here.
import 'package:flutter_test/flutter_test.dart';

import 'package:lw13/models/diary_entry.dart';
import 'package:lw13/utils/formatters.dart';

void main() {
  test('DiaryEntry survives toJson -> fromJson', () {
    final entry = DiaryEntry(
      id: '1',
      imagePath: '/data/diary_1.jpg',
      caption: 'Campus Quad',
      latitude: 43.238949,
      longitude: 76.889709,
      altitude: 850.5,
      accuracy: 12.4,
      createdAt: DateTime(2026, 11, 24, 14, 30, 15),
    );
    final copy = DiaryEntry.fromJson(entry.toJson());
    expect(copy.caption, 'Campus Quad');
    expect(copy.latitude, 43.238949);
    expect(copy.createdAt, DateTime(2026, 11, 24, 14, 30, 15));
  });

  test('formatters', () {
    expect(
      formatCoordinates(43.238949, 76.889709),
      '43.2389° N, 76.8897° E',
    );
    expect(
      formatDateTime(DateTime(2026, 11, 24, 14, 30, 15)),
      '2026-11-24 14:30:15',
    );
  });
}
