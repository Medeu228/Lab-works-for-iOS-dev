import 'dart:io';

import 'package:flutter/material.dart';

import '../models/diary_entry.dart';
import '../utils/formatters.dart';

/// Feed row: thumbnail, caption, coordinates, formatted time.
class DiaryEntryTile extends StatelessWidget {
  const DiaryEntryTile({super.key, required this.entry});

  final DiaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(entry.imagePath),
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            cacheWidth: 192, // decode a small version -> less memory
            errorBuilder: (context, error, stackTrace) => Container(
              width: 64,
              height: 64,
              color: scheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        title: Text(
          entry.caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${formatCoordinates(entry.latitude, entry.longitude)}'
          '  ± ${entry.accuracy.toStringAsFixed(0)} m\n'
          '${formatDateTime(entry.createdAt)}',
        ),
        isThreeLine: true,
      ),
    );
  }
}
