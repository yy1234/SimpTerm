import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simptem/core/theme/app_theme.dart';
import 'package:simptem/app_shell.dart';

class SimpTermApp extends StatelessWidget {
  const SimpTermApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const AppShell(),
      ),
    );
  }
}
