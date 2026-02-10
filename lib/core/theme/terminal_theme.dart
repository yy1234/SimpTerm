import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';

/// Terminal color theme presets.
class AppTerminalTheme {
  final String id;
  final String name;
  final TerminalTheme data;

  const AppTerminalTheme({
    required this.id,
    required this.name,
    required this.data,
  });

  static const defaultDark = AppTerminalTheme(
    id: 'default_dark',
    name: 'Default Dark',
    data: TerminalTheme(
      cursor: Color(0xFFE2E8F0),
      selection: Color(0x403B82F6),
      foreground: Color(0xFFE2E8F0),
      background: Color(0xFF0A0E1A),
      black: Color(0xFF1E293B),
      white: Color(0xFFE2E8F0),
      red: Color(0xFFEF4444),
      green: Color(0xFF22C55E),
      yellow: Color(0xFFEAB308),
      blue: Color(0xFF3B82F6),
      magenta: Color(0xFFA855F7),
      cyan: Color(0xFF06B6D4),
      brightBlack: Color(0xFF475569),
      brightWhite: Color(0xFFF8FAFC),
      brightRed: Color(0xFFF87171),
      brightGreen: Color(0xFF4ADE80),
      brightYellow: Color(0xFFFDE047),
      brightBlue: Color(0xFF60A5FA),
      brightMagenta: Color(0xFFC084FC),
      brightCyan: Color(0xFF22D3EE),
      searchHitBackground: Color(0x403B82F6),
      searchHitBackgroundCurrent: Color(0x803B82F6),
      searchHitForeground: Color(0xFFE2E8F0),
    ),
  );

  static const defaultLight = AppTerminalTheme(
    id: 'default_light',
    name: 'Default Light',
    data: TerminalTheme(
      cursor: Color(0xFF1E293B),
      selection: Color(0x303B82F6),
      foreground: Color(0xFF1E293B),
      background: Color(0xFFF8FAFC),
      black: Color(0xFF1E293B),
      white: Color(0xFFF8FAFC),
      red: Color(0xFFDC2626),
      green: Color(0xFF16A34A),
      yellow: Color(0xFFCA8A04),
      blue: Color(0xFF2563EB),
      magenta: Color(0xFF9333EA),
      cyan: Color(0xFF0891B2),
      brightBlack: Color(0xFF64748B),
      brightWhite: Color(0xFFFFFFFF),
      brightRed: Color(0xFFEF4444),
      brightGreen: Color(0xFF22C55E),
      brightYellow: Color(0xFFEAB308),
      brightBlue: Color(0xFF3B82F6),
      brightMagenta: Color(0xFFA855F7),
      brightCyan: Color(0xFF06B6D4),
      searchHitBackground: Color(0x303B82F6),
      searchHitBackgroundCurrent: Color(0x603B82F6),
      searchHitForeground: Color(0xFF1E293B),
    ),
  );

  static const dracula = AppTerminalTheme(
    id: 'dracula',
    name: 'Dracula',
    data: TerminalTheme(
      cursor: Color(0xFFF8F8F2),
      selection: Color(0x405A5D7A),
      foreground: Color(0xFFF8F8F2),
      background: Color(0xFF282A36),
      black: Color(0xFF21222C),
      white: Color(0xFFF8F8F2),
      red: Color(0xFFFF5555),
      green: Color(0xFF50FA7B),
      yellow: Color(0xFFF1FA8C),
      blue: Color(0xFFBD93F9),
      magenta: Color(0xFFFF79C6),
      cyan: Color(0xFF8BE9FD),
      brightBlack: Color(0xFF6272A4),
      brightWhite: Color(0xFFFFFFFF),
      brightRed: Color(0xFFFF6E6E),
      brightGreen: Color(0xFF69FF94),
      brightYellow: Color(0xFFFFFFA5),
      brightBlue: Color(0xFFD6ACFF),
      brightMagenta: Color(0xFFFF92DF),
      brightCyan: Color(0xFFA4FFFF),
      searchHitBackground: Color(0x405A5D7A),
      searchHitBackgroundCurrent: Color(0x805A5D7A),
      searchHitForeground: Color(0xFFF8F8F2),
    ),
  );

  static const nord = AppTerminalTheme(
    id: 'nord',
    name: 'Nord',
    data: TerminalTheme(
      cursor: Color(0xFFD8DEE9),
      selection: Color(0x404B566A),
      foreground: Color(0xFFD8DEE9),
      background: Color(0xFF2E3440),
      black: Color(0xFF3B4252),
      white: Color(0xFFECEFF4),
      red: Color(0xFFBF616A),
      green: Color(0xFFA3BE8C),
      yellow: Color(0xFFEBCB8B),
      blue: Color(0xFF81A1C1),
      magenta: Color(0xFFB48EAD),
      cyan: Color(0xFF88C0D0),
      brightBlack: Color(0xFF4C566A),
      brightWhite: Color(0xFFFFFFFF),
      brightRed: Color(0xFFD08770),
      brightGreen: Color(0xFFB5D19A),
      brightYellow: Color(0xFFF3D9A2),
      brightBlue: Color(0xFF8FBCBB),
      brightMagenta: Color(0xFFC9A7C2),
      brightCyan: Color(0xFFA3D0DD),
      searchHitBackground: Color(0x404B566A),
      searchHitBackgroundCurrent: Color(0x804B566A),
      searchHitForeground: Color(0xFFD8DEE9),
    ),
  );

  static const oneDark = AppTerminalTheme(
    id: 'one_dark',
    name: 'One Dark',
    data: TerminalTheme(
      cursor: Color(0xFFABB2BF),
      selection: Color(0x404E5666),
      foreground: Color(0xFFABB2BF),
      background: Color(0xFF282C34),
      black: Color(0xFF282C34),
      white: Color(0xFFABB2BF),
      red: Color(0xFFE06C75),
      green: Color(0xFF98C379),
      yellow: Color(0xFFE5C07B),
      blue: Color(0xFF61AFEF),
      magenta: Color(0xFFC678DD),
      cyan: Color(0xFF56B6C2),
      brightBlack: Color(0xFF5C6370),
      brightWhite: Color(0xFFFFFFFF),
      brightRed: Color(0xFFEF7A85),
      brightGreen: Color(0xFFAAD88A),
      brightYellow: Color(0xFFF2D18D),
      brightBlue: Color(0xFF74BDF2),
      brightMagenta: Color(0xFFD58AE8),
      brightCyan: Color(0xFF6FC3CF),
      searchHitBackground: Color(0x404E5666),
      searchHitBackgroundCurrent: Color(0x804E5666),
      searchHitForeground: Color(0xFFABB2BF),
    ),
  );

  static const solarizedDark = AppTerminalTheme(
    id: 'solarized_dark',
    name: 'Solarized Dark',
    data: TerminalTheme(
      cursor: Color(0xFF93A1A1),
      selection: Color(0x4049667A),
      foreground: Color(0xFF93A1A1),
      background: Color(0xFF002B36),
      black: Color(0xFF073642),
      white: Color(0xFFEEE8D5),
      red: Color(0xFFDC322F),
      green: Color(0xFF859900),
      yellow: Color(0xFFB58900),
      blue: Color(0xFF268BD2),
      magenta: Color(0xFFD33682),
      cyan: Color(0xFF2AA198),
      brightBlack: Color(0xFF586E75),
      brightWhite: Color(0xFFFDF6E3),
      brightRed: Color(0xFFCB4B16),
      brightGreen: Color(0xFF93A1A1),
      brightYellow: Color(0xFFE6D293),
      brightBlue: Color(0xFF6CB6E8),
      brightMagenta: Color(0xFFE57DB2),
      brightCyan: Color(0xFF6DCFC8),
      searchHitBackground: Color(0x4049667A),
      searchHitBackgroundCurrent: Color(0x8049667A),
      searchHitForeground: Color(0xFFEEE8D5),
    ),
  );

  static const gruvboxDark = AppTerminalTheme(
    id: 'gruvbox_dark',
    name: 'Gruvbox Dark',
    data: TerminalTheme(
      cursor: Color(0xFFEBDBB2),
      selection: Color(0x40504A44),
      foreground: Color(0xFFEBDBB2),
      background: Color(0xFF282828),
      black: Color(0xFF3C3836),
      white: Color(0xFFFBF1C7),
      red: Color(0xFFFB4934),
      green: Color(0xFFB8BB26),
      yellow: Color(0xFFFABD2F),
      blue: Color(0xFF83A598),
      magenta: Color(0xFFD3869B),
      cyan: Color(0xFF8EC07C),
      brightBlack: Color(0xFF665C54),
      brightWhite: Color(0xFFFFF7D5),
      brightRed: Color(0xFFFC6B56),
      brightGreen: Color(0xFFD5D85A),
      brightYellow: Color(0xFFFCCD5B),
      brightBlue: Color(0xFFA4B9AA),
      brightMagenta: Color(0xFFE1A3B6),
      brightCyan: Color(0xFFA7D69A),
      searchHitBackground: Color(0x40504A44),
      searchHitBackgroundCurrent: Color(0x80504A44),
      searchHitForeground: Color(0xFFEBDBB2),
    ),
  );

  static const List<AppTerminalTheme> presets = [
    defaultDark,
    defaultLight,
    dracula,
    nord,
    oneDark,
    solarizedDark,
    gruvboxDark,
  ];

  static AppTerminalTheme? byId(String id) {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  static AppTerminalTheme resolve(String id, Brightness brightness) {
    if (id == 'system') {
      return brightness == Brightness.dark ? defaultDark : defaultLight;
    }

    final preset = byId(id);
    if (preset != null) return preset;

    return brightness == Brightness.dark ? defaultDark : defaultLight;
  }
}
