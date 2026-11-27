import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

/// Why we could not get a photo.
enum MediaFailure { cameraDenied, cameraDeniedForever, unknown }

class MediaException implements Exception {
  const MediaException(this.reason, this.message);
  final MediaFailure reason;
  final String message;
}

/// Camera + gallery through image_picker.
class MediaService {
  final _picker = ImagePicker();

  /// Returns the picked photo, or null if the user pressed "Cancel".
  Future<File?> pickPhoto(ImageSource source) async {
    // CAMERA is declared in AndroidManifest, so Android requires us to
    // hold it at runtime before opening the camera -> ask first.
    // The gallery needs no request: Android 13+ Photo Picker and the
    // iOS PHPicker give access only to the photo the user selects.
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (status.isPermanentlyDenied) {
        throw const MediaException(
          MediaFailure.cameraDeniedForever,
          'Camera access is blocked. Enable it in Settings.',
        );
      }
      if (!status.isGranted && !status.isLimited) {
        throw const MediaException(
          MediaFailure.cameraDenied,
          'Camera permission denied.',
        );
      }
    }

    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80, // JPEG quality 0-100 -> much smaller file
        maxWidth: 1080, // resize: 4000 px photo -> 1080 px wide
      );
      return picked == null ? null : File(picked.path);
    } on PlatformException catch (e) {
      // e.g. iOS "camera_access_denied", no camera on a simulator
      throw MediaException(
        MediaFailure.unknown,
        e.message ?? 'Could not open ${source.name}.',
      );
    }
  }
}
