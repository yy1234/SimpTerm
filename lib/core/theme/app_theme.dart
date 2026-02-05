import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData light() {
    const seed = Color(0xFF3B82F6);
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      background: const Color(0xFFF8FAFC),
      surface: const Color(0xFFFFFFFF),
    );
    final scheme = baseScheme.copyWith(primary: seed);
    final baseText = ThemeData.light().textTheme;
    final textTheme = GoogleFonts.config.allowRuntimeFetching
        ? GoogleFonts.ibmPlexSansTextTheme(baseText)
        : baseText;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.background,
      textTheme: textTheme,
    );
  }

  static ThemeData dark() {
    const seed = Color(0xFF3B82F6);
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
      background: const Color(0xFF0F172A),
      surface: const Color(0xFF111827),
    );
    final scheme = baseScheme.copyWith(primary: seed);
    final baseText = ThemeData.dark().textTheme;
    final textTheme = GoogleFonts.config.allowRuntimeFetching
        ? GoogleFonts.ibmPlexSansTextTheme(baseText)
        : baseText;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      textTheme: textTheme,
    );
  }
}
