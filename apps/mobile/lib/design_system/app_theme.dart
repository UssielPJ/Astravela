import 'package:flutter/material.dart';

abstract final class AstroColors {
  static const space = Color(0xFF050812);
  static const night = Color(0xFF0B1221);
  static const instrument = Color(0xFF142137);
  static const technical = Color(0xFF263950);
  static const textPrimary = Color(0xFFF1F5FF);
  static const textSecondary = Color(0xFF9FADC5);
  static const navigation = Color(0xFF69D9FF);
  static const favorable = Color(0xFF78E2CE);
  static const deepSpace = Color(0xFFAA96FF);
  static const celestial = Color(0xFFF4CB86);
  static const warning = Color(0xFFFF827F);
  static const solar = Color(0xFFFFAA70);
  static const redSpace = Color(0xFF100303);
  static const redInstrument = Color(0xFF2A0909);
  static const redAccent = Color(0xFFFF625A);
}

ThemeData buildAstravelaTheme({required bool redMode}) {
  final accent = redMode ? AstroColors.redAccent : AstroColors.navigation;
  final background = redMode ? AstroColors.redSpace : AstroColors.space;
  final surface = redMode ? AstroColors.redInstrument : AstroColors.instrument;
  final scheme = ColorScheme.dark(
    primary: accent,
    onPrimary: AstroColors.space,
    secondary: redMode ? const Color(0xFFFF938C) : AstroColors.favorable,
    surface: surface,
    onSurface: redMode ? const Color(0xFFFFD5D2) : AstroColors.textPrimary,
    error: AstroColors.warning,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: scheme,
    textTheme: ThemeData.dark().textTheme
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface)
        .copyWith(
          headlineMedium: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
            color: scheme.onSurface,
          ),
          headlineSmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: redMode
                ? const Color(0xFFDDA6A2)
                : AstroColors.textSecondary,
          ),
          labelLarge: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
    cardTheme: CardThemeData(
      color: surface.withValues(alpha: 0.92),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: redMode ? const Color(0xFF61221F) : AstroColors.technical,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor:
          (redMode ? const Color(0xFF150505) : const Color(0xFF09101D))
              .withValues(alpha: 0.98),
      indicatorColor: accent.withValues(alpha: 0.16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
  );
}
