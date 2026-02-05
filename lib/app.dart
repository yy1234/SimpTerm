import 'package:flutter/material.dart';
import 'package:simptem/core/theme/app_theme.dart';

class SimpTermApp extends StatelessWidget {
  const SimpTermApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: Text('Hosts'),
      ),
    );
  }
}
