import 'package:flutter/material.dart';

/// Central place for colours and the light/dark [ThemeData] used by the app.
class AppTheme {
  const AppTheme._();

  static const Color primary = Color(0xFF6D5EF6);
  static const Color accent = Color(0xFF1FB6A6);
  static const Color correct = Color(0xFF2ECC71);
  static const Color wrong = Color(0xFFE74C3C);
  static const Color streakColor = Color(0xFFFF8A3D);

  static const Color _lightSurface = Color(0xFFF6F6FB);
  static const Color _darkSurface = Color(0xFF15151F);
  static const Color _darkCard = Color(0xFF20202E);

  /// Muted secondary text colour that adapts to the current theme.
  static Color muted(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface.withOpacity(0.6);

  /// A card / tile surface colour that adapts to the current theme.
  static Color card(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? _darkCard
          : Colors.white;

  static Color divider(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.white24
          : Colors.black12;

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      primary: primary,
      secondary: accent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? _darkSurface : _lightSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textTheme: Typography.material2021(platform: TargetPlatform.android)
          .black
          .apply(
            bodyColor: scheme.onSurface,
            displayColor: scheme.onSurface,
          )
          .copyWith(
            displaySmall: TextStyle(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
            headlineMedium: TextStyle(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
            titleLarge: TextStyle(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
    );
  }
}
