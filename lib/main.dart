import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/app.dart';
import 'package:simptem/core/di/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    SimpTermApp(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    ),
  );
}
