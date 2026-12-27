import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  /// Night sky. Also used by the native splash screen (values/colors.xml).
  static const space = Color(0xFF101B3F);
  static const spaceLight = Color(0xFF22348A);

  /// Outlines and text on bright surfaces.
  static const ink = space;

  static const card = Color(0xFF1D2C66);
  static const cardRaised = Color(0xFF2A3C80);
  static const line = Color(0xFF3A4D96);

  static const text = Color(0xFFFFFDF6);
  static const textDim = Color(0xFFB8C4EC);

  static const mint = Color(0xFF35E0B8);
  static const mintDark = Color(0xFF12967A);
  static const sun = Color(0xFFFFCB2E);
  static const sunDark = Color(0xFFC98600);
  static const coral = Color(0xFFFF6F91);
  static const coralDark = Color(0xFFC43A62);
  static const violet = Color(0xFF8E86F5);
  static const violetDark = Color(0xFF6457D6);
  static const gum = Color(0xFFFF7FA6);
  static const gumLight = Color(0xFFFFA9C3);
  static const gumDark = Color(0xFFD9446C);
  static const enamel = Color(0xFFFFFDF6);
  static const enamelShade = Color(0xFFD9E3F7);
  static const wire = Color(0xFFC9D4F0);
}

abstract final class AppText {
  static const displayFamily = 'BagelFatOne';
  static const bodyFamily = 'Nunito';

  static TextStyle display(double size, {Color color = AppColors.text}) =>
      TextStyle(
        fontFamily: displayFamily,
        fontSize: size,
        height: 1.1,
        color: color,
        letterSpacing: 0.2,
      );

  /// For times and scores. The display font is fun, but its zero is not.
  static TextStyle number(double size, {Color color = AppColors.text}) => body(
    size,
    color: color,
    weight: 900,
  ).copyWith(height: 1.1, letterSpacing: -size * 0.01);

  static TextStyle body(
    double size, {
    Color color = AppColors.text,
    int weight = 700,
  }) => TextStyle(
    fontFamily: bodyFamily,
    fontSize: size,
    height: 1.3,
    letterSpacing: 0,
    color: color,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.mint,
    onPrimary: AppColors.ink,
    primaryContainer: AppColors.mint,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.sun,
    onSecondary: AppColors.ink,
    tertiary: AppColors.violet,
    onTertiary: AppColors.ink,
    tertiaryContainer: AppColors.sun,
    onTertiaryContainer: AppColors.ink,
    error: AppColors.coral,
    onError: AppColors.ink,
    surface: AppColors.card,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.textDim,
    surfaceContainerLow: AppColors.card,
    surfaceContainer: AppColors.card,
    surfaceContainerHigh: AppColors.card,
    surfaceContainerHighest: AppColors.cardRaised,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.space,
    fontFamily: AppText.bodyFamily,
    textTheme: TextTheme(
      headlineSmall: AppText.display(22),
      titleLarge: AppText.display(20),
      titleMedium: AppText.body(17, weight: 800),
      bodyLarge: AppText.body(16),
      bodyMedium: AppText.body(15),
      bodySmall: AppText.body(13, color: AppColors.textDim),
      labelLarge: AppText.body(16, weight: 800),
      labelMedium: AppText.body(13, weight: 800),
      labelSmall: AppText.body(12, weight: 800),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      showDragHandle: true,
      dragHandleColor: AppColors.line,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.enamel,
      contentTextStyle: AppText.body(15, color: AppColors.ink),
      actionTextColor: AppColors.violetDark,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
