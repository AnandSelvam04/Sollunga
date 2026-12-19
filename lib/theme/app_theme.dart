import 'package:flutter/material.dart';

/// Central place for colours and the light/dark [ThemeData] used by the app.
class AppTheme {
  const AppTheme._();

  static const Color primary = Color(0xFF6D5EF6);
  static const Color accent = Color(0xFF1FB6A6);
  static const Color correct = Color(0xFF2ECC71);
  static const Color wrong = Color(0xFFE74C3C);
  static const Color streakColor = Color(0xFFFF8A3D);

  /// The corner radius of cards and tiles everywhere in the app.
  static const double radius = 18;

  static const Color _lightSurface = Color(0xFFF6F6FB);
  static const Color _darkSurface = Color(0xFF15151F);
  static const Color _darkCard = Color(0xFF20202E);

  /// Muted secondary text colour that adapts to the current theme. Dark
  /// enough to read comfortably on the page background.
  static Color muted(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface.withOpacity(0.68);

  /// [color] as text on a pale tint of itself: a little darker in light mode
  /// and a little lighter in dark mode, so labels stay easy to read.
  static Color readable(BuildContext context, Color color) {
    final hsl = HSLColor.fromColor(color);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final lightness = dark
        ? (hsl.lightness + 0.12).clamp(0.0, 0.85)
        : (hsl.lightness - 0.14).clamp(0.2, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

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
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle:
            Typography.material2021(platform: TargetPlatform.android)
                .black
                .titleLarge!
                .copyWith(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: scheme.onSurface,
                ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? _darkCard : Colors.white,
        indicatorColor: primary.withOpacity(isDark ? 0.35 : 0.16),
        elevation: 3,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      cardTheme: CardThemeData(
        color: isDark ? _darkCard : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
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
