import 'package:flutter/material.dart';

class C {
  static const green = Color(0xFF1FA35B);
  static const greenDark = Color(0xFF168A4A);
  static const greenMid = Color(0xFF0F6B3C);
  static const greenDeep = Color(0xFF06331F);
  static const tint = Color(0xFFEAF8F0);
  static const tint2 = Color(0xFFCDEEDB);
  static const lime = Color(0xFF8EE3AC);
  static const ink = Color(0xFF1C1C1C);
  static const muted = Color(0xFF7B857F);
  static const line = Color(0xFFE3EBE6);
  static const red = Color(0xFFD93025);
  static const yellow = Color(0xFFFFD23F);
}

const heroGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [C.greenDeep, Color(0xFF0B5A33), C.greenDark],
);
const buttonGradient = LinearGradient(colors: [Color(0xFF25B96A), C.greenDark]);

ThemeData buildTheme(bool dark) {
  final base = ColorScheme.fromSeed(seedColor: C.green, brightness: dark ? Brightness.dark : Brightness.light, primary: C.green);
  return ThemeData(
    useMaterial3: true,
    colorScheme: base,
    scaffoldBackgroundColor: dark ? const Color(0xFF0E1511) : Colors.white,
    cardColor: dark ? const Color(0xFF17211B) : Colors.white,
    dividerColor: dark ? const Color(0xFF26332B) : C.line,
    hintColor: dark ? const Color(0xFF9AA79F) : C.muted,
    appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF0F2A1C),
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
    ),
  );
}

extension Ctx on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get card => Theme.of(this).cardColor;
  Color get muted => Theme.of(this).hintColor;
  Color get soft => isDark ? const Color(0xFF1B2820) : const Color(0xFFF1F7F3);
  Color get pageBg => isDark ? const Color(0xFF0E1511) : const Color(0xFFF5FAF7);
  Color get line => Theme.of(this).dividerColor;
  Color get tintBg => isDark ? const Color(0xFF16301F) : C.tint;
}
