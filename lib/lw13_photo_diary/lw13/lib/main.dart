import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/diary_screen.dart';
import 'services/diary_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // plugins need the binding
  final prefs = await SharedPreferences.getInstance();
  runApp(PhotoDiaryApp(storage: DiaryStorage(prefs)));
}

class PhotoDiaryApp extends StatelessWidget {
  const PhotoDiaryApp({super.key, required this.storage});

  final DiaryStorage storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Narxoz Photo Journal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFFB71C1C),
      ),
      home: DiaryScreen(storage: storage),
    );
  }
}
