import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/diary_entry.dart';
import '../models/geo_point.dart';
import '../services/diary_storage.dart';
import '../services/location_service.dart';
import '../services/media_service.dart';
import '../widgets/diary_entry_tile.dart';
import '../widgets/location_card.dart';
import '../widgets/photo_preview.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key, required this.storage});

  final DiaryStorage storage;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final _media = MediaService();
  final _location = LocationService();
  final _captionController = TextEditingController();

  File? _photo; // current photo (not saved yet)
  GeoPoint? _point; // current GPS reading
  bool _isLocating = false; // spinner while waiting for GPS lock
  bool _isSaving = false;
  late List<DiaryEntry> _entries;

  @override
  void initState() {
    super.initState();
    _entries = widget.storage.loadEntries(); // offline: restore saved diary
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  // ---------------- Task 2: camera / gallery ----------------

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await _media.pickPhoto(source);
      if (photo == null || !mounted) return; // user pressed Cancel
      setState(() => _photo = photo);
      _fetchLocation(); // geotag automatically after capture
    } on MediaException catch (e) {
      if (!mounted) return;
      _showSnack(
        e.message,
        isError: true,
        action: e.reason == MediaFailure.cameraDeniedForever
            ? SnackBarAction(
                label: 'Settings',
                onPressed: _location.openAppSettings,
              )
            : null,
      );
    }
  }

  /// Tapping the preview box opens a bottom sheet with both sources.
  void _showSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Camera'),
              subtitle: const Text('Take a new photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              subtitle: const Text('Choose an existing picture'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Task 3: GPS ----------------

  Future<void> _fetchLocation() async {
    if (_isLocating) return;
    setState(() => _isLocating = true);
    try {
      final point = await _location.getCurrentLocation();
      if (!mounted) return;
      setState(() => _point = point);
    } on LocationException catch (e) {
      if (!mounted) return;
      switch (e.reason) {
        case LocationFailure.serviceDisabled:
          _showEnableGpsDialog();
        case LocationFailure.deniedForever:
          _showSnack(
            e.message,
            isError: true,
            action: SnackBarAction(
              label: 'Settings',
              onPressed: _location.openAppSettings,
            ),
          );
        case LocationFailure.denied:
        case LocationFailure.timeout:
        case LocationFailure.unknown:
          _showSnack(e.message, isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  /// Task 1 safety check: GPS is off -> ask the user to turn it on.
  void _showEnableGpsDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.location_off_outlined),
        title: const Text('Turn on GPS'),
        content: const Text(
          'Location services are disabled. Enable them to geotag your photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _location.openLocationSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  // ---------------- Task 4: save + feed ----------------

  Future<void> _saveEntry() async {
    final photo = _photo;
    final point = _point;
    final caption = _captionController.text.trim();

    if (photo == null) {
      _showSnack('Take or pick a photo first');
      return;
    }
    if (point == null) {
      _showSnack('Fetch your GPS location first');
      return;
    }
    if (caption.isEmpty) {
      _showSnack('Write a caption');
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final savedPath = await widget.storage.persistPhoto(photo, id);
      final entry = DiaryEntry(
        id: id,
        imagePath: savedPath,
        caption: caption,
        latitude: point.latitude,
        longitude: point.longitude,
        altitude: point.altitude,
        accuracy: point.accuracy,
        createdAt: point.timestamp,
      );
      final updated = [entry, ..._entries]; // newest on top
      await widget.storage.saveEntries(updated);
      if (!mounted) return;
      setState(() {
        _entries = updated;
        _photo = null; // clear the form for the next moment
        _point = null;
        _captionController.clear();
      });
      _showSnack('Entry saved to diary');
    } on FileSystemException catch (e) {
      if (mounted) {
        _showSnack('Could not save photo: ${e.message}', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    final updated = _entries.where((e) => e.id != entry.id).toList();
    setState(() => _entries = updated);
    await widget.storage.saveEntries(updated);
    await widget.storage.deletePhoto(entry.imagePath);
    if (mounted) _showSnack('Deleted "${entry.caption}"');
  }

  void _showSnack(String text, {bool isError = false, SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade700 : null,
          action: action,
        ),
      );
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.photo_camera),
            SizedBox(width: 8),
            Text('Narxoz Photo Journal'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          PhotoPreview(photo: _photo, onTap: _showSourceSheet),
          const SizedBox(height: 12),
          LocationCard(point: _point, isLoading: _isLocating),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take Photo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Pick Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _isLocating ? null : _fetchLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('Fetch Current GPS Location'),
          ),

          const Divider(height: 32),

          TextField(
            controller: _captionController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Campus Quad at Narxoz',
              prefixIcon: Icon(Icons.edit_note),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _isSaving ? null : _saveEntry,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text('Save Entry to Diary'),
          ),

          const SizedBox(height: 28),
          Text(
            'Diary Entries (${_entries.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (_entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No entries yet - capture your first moment!',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            for (final entry in _entries)
              Dismissible(
                key: ValueKey(entry.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  color: Colors.red,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => _deleteEntry(entry),
                child: DiaryEntryTile(entry: entry),
              ),
        ],
      ),
    );
  }
}
