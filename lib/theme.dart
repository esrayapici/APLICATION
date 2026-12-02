import 'package:material_ui/material_ui.dart';

/// Uygulama renkleri: "Zümrüt ve Altın" paleti (ESRAA'nın seçtiği 4 renk):
///   #123F36 koyu zümrüt, #2A6B5C orman yeşili, #C49A45 altın, #E8DCC4 krem.
/// Diğer tonlar bu dört renkten türetildi. Renk değişikliği için yalnızca bu dosya yeterli.
class AppColors {
  const AppColors._();

  // Seçilen palet
  static const emerald = Color(0xFF123F36);
  static const forest = Color(0xFF2A6B5C);
  static const gold = Color(0xFFC49A45);
  static const cream = Color(0xFFE8DCC4);

  // Roller
  static const background = Color(0xFF0A241F); // zümrütün en koyusu
  static const card = Color(0xFF0F3029);
  static const cardHigh = emerald;
  static const line = Color(0xFF1D4E43);
  static const lineStrong = forest;
  static const primary = gold;
  static const primaryLight = Color(0xFFDDBB72);
  static const primaryContainer = Color(0xFF3A3019);
  static const onPrimary = Color(0xFF0A241F);
  static const accent = Color(0xFF7CC4AE); // orman yeşilinin parlak tonu (yazı ve ikon için)
  static const onAccent = Color(0xFF0A241F);
  static const hot = cream;
  static const text = Color(0xFFF3ECDD);
  static const textMuted = Color(0xFFA9B8AE);

  /// İmza geçiş: altın -> krem (beğen düğmesi, seçili menü, ilerleme).
  static const signature = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, cream],
  );

  /// Altın ışıltı gölgesi.
  static List<BoxShadow> glow([Color color = gold]) => [
        BoxShadow(color: color.withValues(alpha: 0.40), blurRadius: 24, spreadRadius: -4),
      ];
}

/// Değişken yazı tipinde kalınlık.
List<FontVariation> _w(double weight) => [FontVariation('wght', weight)];

TextTheme _textTheme() {
  TextStyle display(double size, double weight) => TextStyle(
    fontFamily: 'Bricolage',
    fontSize: size,
    fontWeight: FontWeight.w700,
    fontVariations: _w(weight),
    letterSpacing: -0.2,
    color: AppColors.text,
  );
  TextStyle body(double size, double weight, [Color color = AppColors.text]) =>
      TextStyle(
        fontFamily: 'Inter',
        fontSize: size,
        fontVariations: _w(weight),
        color: color,
      );
  return TextTheme(
    displaySmall: display(36, 800),
    headlineMedium: display(28, 800),
    headlineSmall: display(24, 750),
    titleLarge: display(22, 700),
    titleMedium: body(16, 600),
    titleSmall: body(14, 600),
    bodyLarge: body(16, 400),
    bodyMedium: body(14, 400),
    bodySmall: body(12, 400, AppColors.textMuted),
    labelLarge: body(14, 600),
    labelMedium: body(12, 600),
    labelSmall: body(11, 600),
  );
}

ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.text,
        secondary: AppColors.accent,
        onSecondary: AppColors.onAccent,
        secondaryContainer: AppColors.forest,
        onSecondaryContainer: AppColors.cream,
        tertiary: AppColors.hot,
        surface: AppColors.background,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.textMuted,
        surfaceContainerLowest: AppColors.background,
        surfaceContainerLow: AppColors.card,
        surfaceContainer: AppColors.card,
        surfaceContainerHigh: AppColors.cardHigh,
        surfaceContainerHighest: AppColors.line,
        outline: AppColors.line,
        outlineVariant: AppColors.lineStrong,
      );

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'Inter',
    textTheme: _textTheme(),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: _textTheme().titleLarge,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: AppColors.line),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.card,
      indicatorColor: AppColors.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontVariations: _w(s.contains(WidgetState.selected) ? 700 : 500),
          color: s.contains(WidgetState.selected)
              ? AppColors.text
              : AppColors.textMuted,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.card,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.onPrimary
              : AppColors.textMuted,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.line,
    ),
    chipTheme: ChipThemeData(
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.card,
      side: const BorderSide(color: AppColors.line),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.cardHigh,
      contentTextStyle: TextStyle(color: AppColors.text),
    ),
  );
}
