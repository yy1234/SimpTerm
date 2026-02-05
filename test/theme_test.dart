import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('app dark theme primary color', () {
    final theme = AppTheme.dark();
    expect(theme.colorScheme.primary, const Color(0xFF3B82F6));
  });
}
