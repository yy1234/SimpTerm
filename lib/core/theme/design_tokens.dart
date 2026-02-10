import 'package:flutter/material.dart';

/// Consistent spacing scale used across the app.
abstract class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double xxxxl = 48;
}

/// Consistent border-radius scale used across the app.
abstract class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 999;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get fullAll => BorderRadius.circular(full);
}

/// Consistent animation durations.
abstract class AppDuration {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
}

/// Inset shortcuts.
abstract class AppInsets {
  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: AppSpacing.xl);
  static const EdgeInsets pageLg = EdgeInsets.all(AppSpacing.xl);
  static const EdgeInsets card = EdgeInsets.all(AppSpacing.lg);
}
