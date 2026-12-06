import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Shared warm-light and charcoal-dark palettes for Pizza Pete.
abstract final class PizzaPeteTheme {
  static const _storage = FlutterSecureStorage();
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.light);

  static bool get isDark => mode.value == ThemeMode.dark;
  static Color get tomato => isDark ? const Color(0xFFF16C50) : const Color(0xFFE65A42);
  static Color get basil => isDark ? const Color(0xFFE8A351) : const Color(0xFFEFA64C);
  static Color get cream => isDark ? const Color(0xFF19140F) : const Color(0xFFFFF8ED);
  static Color get ink => isDark ? const Color(0xFFF8F1E8) : const Color(0xFF302017);
  static Color get muted => isDark ? const Color(0xFFC4B3A2) : const Color(0xFF806E5D);
  static Color get border => isDark ? const Color(0xFF4B3D32) : const Color(0xFFEADFCC);
  static Color get surface => isDark ? const Color(0xFF241D17) : Colors.white;
  static Color get surfaceLight => isDark ? const Color(0xFF352B22) : const Color(0xFFF3EBDD);

  static Future<void> load() async {
    final saved = await _storage.read(key: 'pizza_theme_mode');
    mode.value = saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> toggle() async {
    mode.value = isDark ? ThemeMode.light : ThemeMode.dark;
    await _storage.write(key: 'pizza_theme_mode', value: isDark ? 'dark' : 'light');
  }

  static ThemeData get light => _build(dark: false);
  static ThemeData get dark => _build(dark: true);

  static ThemeData _build({required bool dark}) {
    final tomato = dark ? const Color(0xFFF16C50) : const Color(0xFFE65A42);
    final basil = dark ? const Color(0xFFE8A351) : const Color(0xFFEFA64C);
    final page = dark ? const Color(0xFF19140F) : const Color(0xFFFFF8ED);
    final ink = dark ? const Color(0xFFF8F1E8) : const Color(0xFF302017);
    final muted = dark ? const Color(0xFFC4B3A2) : const Color(0xFF806E5D);
    final border = dark ? const Color(0xFF4B3D32) : const Color(0xFFEADFCC);
    final surface = dark ? const Color(0xFF241D17) : Colors.white;
    final surfaceLight = dark ? const Color(0xFF352B22) : const Color(0xFFF3EBDD);
    final scheme = ColorScheme.fromSeed(
      seedColor: tomato,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: tomato,
      onPrimary: Colors.white,
      secondary: basil,
      onSecondary: dark ? ink : const Color(0xFF302017),
      surface: surface,
      onSurface: ink,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: page,
      appBarTheme: AppBarTheme(backgroundColor: page, foregroundColor: ink, surfaceTintColor: Colors.transparent, elevation: 0),
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink).copyWith(
        headlineMedium: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1, color: ink),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, color: ink),
        bodyMedium: TextStyle(color: muted, height: 1.5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(color: muted),
        hintStyle: TextStyle(color: muted),
        prefixIconColor: tomato,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: tomato, width: 1.7)),
      ),
      cardTheme: CardThemeData(color: surface, surfaceTintColor: Colors.transparent, elevation: 1, shadowColor: ink.withValues(alpha: .07), margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: border))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: tomato, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15), textStyle: const TextStyle(fontWeight: FontWeight.w700), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: basil, foregroundColor: dark ? ink : const Color(0xFF302017))),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: tomato)),
      chipTheme: base.chipTheme.copyWith(backgroundColor: surfaceLight, selectedColor: tomato.withValues(alpha: .18), side: BorderSide.none, labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w700), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: tomato),
    );
  }
}
