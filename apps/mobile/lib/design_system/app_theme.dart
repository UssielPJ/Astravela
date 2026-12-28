import 'package:flutter/material.dart';

abstract final class AstroColors {
  static const surface = Color(0xFF07080C);
  static const surfaceBandA = Color(0xFF0B0D13);
  static const surfaceBandB = Color(0xFF0E1118);
  static const stellarBrass = Color(0xFFD4B475);
  static const onSurface = Color(0xFFF2EFE9);
  static const onSurfaceMuted = Color(0xFF9A968E);
  static const outline = Color(0xFF25231F);
  static const divider = Color(0x24D4B475);
  static const statusInfo = Color(0xFF7AA2C7);
  static const statusWarn = Color(0xFFC98A5B);
  static const redSurface = Color(0xFF090303);
  static const redBandA = Color(0xFF120505);
  static const redBandB = Color(0xFF190707);
  static const redBrass = Color(0xFFE06A61);
  static const redOnSurface = Color(0xFFFFD8D3);
  static const redMuted = Color(0xFFBE817B);
  static const redOutline = Color(0xFF42201D);
  static const redDivider = Color(0x38E06A61);
  static const redInfo = Color(0xFFC06D67);
  static const redWarn = Color(0xFFE08A62);

  // Compatibility aliases used by retained scientific painters and screens.
  static const space = surface;
  static const night = surfaceBandA;
  static const instrument = surfaceBandB;
  static const technical = outline;
  static const textPrimary = onSurface;
  static const textSecondary = onSurfaceMuted;
  static const navigation = stellarBrass;
  static const favorable = statusInfo;
  static const deepSpace = statusInfo;
  static const celestial = stellarBrass;
  static const warning = statusWarn;
  static const solar = statusWarn;
  static const redSpace = redSurface;
  static const redInstrument = redBandB;
  static const redAccent = redBrass;
}

@immutable
class AstravelaTokens extends ThemeExtension<AstravelaTokens> {
  const AstravelaTokens({
    required this.surface,
    required this.bandA,
    required this.bandB,
    required this.brass,
    required this.text,
    required this.muted,
    required this.outline,
    required this.divider,
    required this.info,
    required this.warn,
    required this.redMode,
  });

  final Color surface;
  final Color bandA;
  final Color bandB;
  final Color brass;
  final Color text;
  final Color muted;
  final Color outline;
  final Color divider;
  final Color info;
  final Color warn;
  final bool redMode;

  static const double pageMargin = 16;
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 24;
  static const double section = 32;
  static const Duration stateDuration = Duration(milliseconds: 90);
  static const Duration bandDuration = Duration(milliseconds: 160);

  static AstravelaTokens of(BuildContext context) =>
      Theme.of(context).extension<AstravelaTokens>()!;

  @override
  AstravelaTokens copyWith({
    Color? surface,
    Color? bandA,
    Color? bandB,
    Color? brass,
    Color? text,
    Color? muted,
    Color? outline,
    Color? divider,
    Color? info,
    Color? warn,
    bool? redMode,
  }) => AstravelaTokens(
    surface: surface ?? this.surface,
    bandA: bandA ?? this.bandA,
    bandB: bandB ?? this.bandB,
    brass: brass ?? this.brass,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    outline: outline ?? this.outline,
    divider: divider ?? this.divider,
    info: info ?? this.info,
    warn: warn ?? this.warn,
    redMode: redMode ?? this.redMode,
  );

  @override
  AstravelaTokens lerp(AstravelaTokens? other, double t) {
    if (other == null) return this;
    return AstravelaTokens(
      surface: Color.lerp(surface, other.surface, t)!,
      bandA: Color.lerp(bandA, other.bandA, t)!,
      bandB: Color.lerp(bandB, other.bandB, t)!,
      brass: Color.lerp(brass, other.brass, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      info: Color.lerp(info, other.info, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      redMode: t < 0.5 ? redMode : other.redMode,
    );
  }
}

ThemeData buildAstravelaTheme({required bool redMode}) {
  final tokens = redMode
      ? const AstravelaTokens(
          surface: AstroColors.redSurface,
          bandA: AstroColors.redBandA,
          bandB: AstroColors.redBandB,
          brass: AstroColors.redBrass,
          text: AstroColors.redOnSurface,
          muted: AstroColors.redMuted,
          outline: AstroColors.redOutline,
          divider: AstroColors.redDivider,
          info: AstroColors.redInfo,
          warn: AstroColors.redWarn,
          redMode: true,
        )
      : const AstravelaTokens(
          surface: AstroColors.surface,
          bandA: AstroColors.surfaceBandA,
          bandB: AstroColors.surfaceBandB,
          brass: AstroColors.stellarBrass,
          text: AstroColors.onSurface,
          muted: AstroColors.onSurfaceMuted,
          outline: AstroColors.outline,
          divider: AstroColors.divider,
          info: AstroColors.statusInfo,
          warn: AstroColors.statusWarn,
          redMode: false,
        );
  final scheme = ColorScheme.dark(
    primary: tokens.brass,
    onPrimary: tokens.surface,
    secondary: tokens.info,
    onSecondary: tokens.surface,
    surface: tokens.bandA,
    onSurface: tokens.text,
    error: tokens.warn,
    onError: tokens.surface,
    outline: tokens.outline,
  );
  const tabular = <FontFeature>[FontFeature.tabularFigures()];
  final textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 44,
      height: 48 / 44,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.5,
      color: tokens.text,
    ),
    displayMedium: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 34,
      height: 38 / 34,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
      color: tokens.text,
    ),
    headlineLarge: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 28,
      height: 32 / 28,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.2,
      color: tokens.text,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 22,
      height: 26 / 22,
      fontWeight: FontWeight.w400,
      color: tokens.text,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Inter',
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w500,
      color: tokens.text,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Inter',
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: tokens.text,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Inter',
      fontSize: 12,
      height: 1.5,
      letterSpacing: 0.1,
      color: tokens.muted,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Inter',
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
      color: tokens.text,
    ),
    labelSmall: TextStyle(
      fontFamily: 'Inter',
      fontSize: 12,
      height: 14 / 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 1,
      color: tokens.muted,
    ),
    titleLarge: TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 20,
      height: 1.2,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.2,
      fontFeatures: tabular,
      color: tokens.text,
    ),
  );
  final rectangular = RoundedRectangleBorder(
    borderRadius: BorderRadius.zero,
    side: BorderSide(color: tokens.divider),
  );
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: tokens.divider),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: tokens.surface,
    colorScheme: scheme,
    fontFamily: 'Inter',
    textTheme: textTheme,
    extensions: [tokens],
    dividerColor: tokens.divider,
    dividerTheme: DividerThemeData(
      color: tokens.divider,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: tokens.bandA,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: rectangular,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.surface,
      foregroundColor: tokens.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineMedium,
      shape: Border(bottom: BorderSide(color: tokens.divider)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: tokens.bandA,
      modalBackgroundColor: tokens.bandA,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: tokens.bandA,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: rectangular,
      titleTextStyle: textTheme.headlineMedium,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: tokens.brass,
        foregroundColor: tokens.surface,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: tokens.brass,
        side: BorderSide(color: tokens.divider),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: tokens.brass,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: tokens.muted,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.bandB,
      labelStyle: TextStyle(color: tokens.muted),
      hintStyle: TextStyle(color: tokens.muted),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: tokens.brass, width: 2),
      ),
    ),
    listTileTheme: ListTileThemeData(
      tileColor: tokens.surface,
      selectedTileColor: tokens.bandA,
      textColor: tokens.text,
      iconColor: tokens.muted,
      selectedColor: tokens.brass,
      shape: Border(bottom: BorderSide(color: tokens.divider)),
      minTileHeight: 48,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? tokens.brass : tokens.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? tokens.brass.withValues(alpha: 0.28)
            : tokens.outline,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: tokens.bandB,
      selectedColor: tokens.bandA,
      disabledColor: tokens.surface,
      labelStyle: textTheme.bodySmall!,
      secondaryLabelStyle: textTheme.bodySmall!.copyWith(color: tokens.brass),
      side: BorderSide(color: tokens.divider),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: tokens.brass,
      linearTrackColor: tokens.outline,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.bandB,
      contentTextStyle: textTheme.bodyMedium,
      actionTextColor: tokens.brass,
      behavior: SnackBarBehavior.fixed,
      shape: Border(top: BorderSide(color: tokens.divider)),
      elevation: 0,
    ),
  );
}

TextStyle monoStyle(
  BuildContext context, {
  double size = 13,
  Color? color,
  FontWeight weight = FontWeight.w400,
}) {
  final tokens = AstravelaTokens.of(context);
  return TextStyle(
    fontFamily: 'JetBrainsMono',
    fontSize: size,
    height: 18 / 13,
    fontWeight: weight,
    color: color ?? tokens.text,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
