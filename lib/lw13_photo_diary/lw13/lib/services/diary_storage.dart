import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';

/// Offline storage:
///  - photo FILES are copied into the app's documents folder
///    (image_picker puts them in a temporary cache that the OS may clear);
///  - METADATA (path, caption, coordinates, time) is one JSON string
///    in SharedPreferences, exactly like the notes in LW11.
class DiaryStorage {
  DiaryStorage(this._prefs);

  final SharedPreferences _prefs;
  static const entriesKey = 'diary_entries_json';

  List<DiaryEntry> loadEntries() {
    final jsonString = _prefs.getString(entriesKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DiaryEntry.fromJson)
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> saveEntries(List<DiaryEntry> entries) async {
    final jsonString = jsonEncode(entries.map((e) => e.toJson()).toList());
    await _prefs.setString(entriesKey, jsonString);
  }

  /// Copies a picked photo into permanent app storage, returns the new path.
  Future<String> persistPhoto(File photo, String id) async {
    final dir = await getApplicationDocumentsDirectory();
    final saved = await photo.copy('${dir.path}/diary_$id.jpg');
    return saved.path;
  }

  Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
