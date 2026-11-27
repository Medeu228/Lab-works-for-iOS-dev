/// One saved moment: photo file + where and when it was taken + caption.
class DiaryEntry {
  final String id;
  final String imagePath; // file inside the app's documents folder
  final String caption;
  final double latitude;
  final double longitude;
  final double altitude; // meters above sea level
  final double accuracy; // GPS accuracy radius in meters
  final DateTime createdAt;

  const DiaryEntry({
    required this.id,
    required this.imagePath,
    required this.caption,
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.accuracy,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'imagePath': imagePath,
    'caption': caption,
    'latitude': latitude,
    'longitude': longitude,
    'altitude': altitude,
    'accuracy': accuracy,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Null-safe and int/double-safe (same rules as LW9 / LW11).
  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
    id: json['id']?.toString() ?? '',
    imagePath: json['imagePath'] as String? ?? '',
    caption: json['caption'] as String? ?? '',
    latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
    longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
    altitude: (json['altitude'] as num?)?.toDouble() ?? 0,
    accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2000),
  );
}
