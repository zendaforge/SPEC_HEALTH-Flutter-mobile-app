import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'spec_colors.dart';

const String specDisplayFont = 'Manrope';
const String specBodyFont = 'Inter';
const String specMonoFont = 'JetBrainsMono';

enum SpecThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  final String label;
  const SpecThemeMode(this.label);

  ThemeMode toFlutterThemeMode() {
    switch (this) {
      case SpecThemeMode.system:
        return ThemeMode.system;
      case SpecThemeMode.light:
        return ThemeMode.light;
      case SpecThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  static SpecThemeMode fromName(String? raw) {
    return SpecThemeMode.values.firstWhere(
      (e) => e.name.toLowerCase() == (raw ?? '').toLowerCase(),
      orElse: () => SpecThemeMode.system,
    );
  }
}

class ThemeController extends ChangeNotifier {
  static const _prefsKey = 'spec_theme_mode';
  SpecThemeMode _mode = SpecThemeMode.system;

  SpecThemeMode get mode => _mode;

  ThemeController() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _mode = SpecThemeMode.fromName(prefs.getString(_prefsKey));
    notifyListeners();
  }

  Future<void> setMode(SpecThemeMode next) async {
    _mode = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, next.name);
  }

  Future<void> toggleLightDark(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await setMode(isDark ? SpecThemeMode.light : SpecThemeMode.dark);
  }
}

TextTheme _buildTextTheme(Color primary, Color muted) {
  return TextTheme(
    displaySmall: TextStyle(
      fontFamily: specDisplayFont,
      fontWeight: FontWeight.w800,
      fontSize: 30,
      height: 1.2,
      letterSpacing: -0.6,
      color: primary,
    ),
    headlineLarge: TextStyle(
      fontFamily: specDisplayFont,
      fontWeight: FontWeight.w700,
      fontSize: 26,
      height: 1.23,
      letterSpacing: -0.4,
      color: primary,
    ),
    headlineMedium: TextStyle(
      fontFamily: specDisplayFont,
      fontWeight: FontWeight.w700,
      fontSize: 22,
      height: 1.27,
      letterSpacing: -0.3,
      color: primary,
    ),
    headlineSmall: TextStyle(
      fontFamily: specDisplayFont,
      fontWeight: FontWeight.w700,
      fontSize: 18,
      height: 1.33,
      letterSpacing: -0.2,
      color: primary,
    ),
    titleLarge: TextStyle(
      fontFamily: specDisplayFont,
      fontWeight: FontWeight.w700,
      fontSize: 17,
      height: 1.35,
      color: primary,
    ),
    titleMedium: TextStyle(
      fontFamily: specDisplayFont,
      fontWeight: FontWeight.w600,
      fontSize: 15,
      height: 1.4,
      color: primary,
    ),
    titleSmall: TextStyle(
      fontFamily: specBodyFont,
      fontWeight: FontWeight.w600,
      fontSize: 13,
      height: 1.38,
      color: primary,
    ),
    bodyLarge: TextStyle(
      fontFamily: specBodyFont,
      fontWeight: FontWeight.w400,
      fontSize: 15,
      height: 1.46,
      color: primary,
    ),
    bodyMedium: TextStyle(
      fontFamily: specBodyFont,
      fontWeight: FontWeight.w400,
      fontSize: 13.5,
      height: 1.4,
      color: primary,
    ),
    bodySmall: TextStyle(
      fontFamily: specBodyFont,
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 1.33,
      color: muted,
    ),
    labelLarge: TextStyle(
      fontFamily: specBodyFont,
      fontWeight: FontWeight.w600,
      fontSize: 13.5,
      height: 1.33,
      letterSpacing: 0.1,
      color: primary,
    ),
    labelMedium: TextStyle(
      fontFamily: specBodyFont,
      fontWeight: FontWeight.w600,
      fontSize: 11.5,
      height: 1.3,
      letterSpacing: 0.25,
      color: muted,
    ),
    labelSmall: TextStyle(
      fontFamily: specMonoFont,
      fontWeight: FontWeight.w500,
      fontSize: 10.5,
      height: 1.33,
      letterSpacing: 0.3,
      color: muted,
    ),
  );
}

class SpecTheme {
  SpecTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: SpecColors.tealPrimary,
      onPrimary: Colors.white,
      primaryContainer: SpecColors.tealSoft,
      onPrimaryContainer: SpecColors.navyDeep,
      secondary: SpecColors.navy,
      onSecondary: Colors.white,
      secondaryContainer: SpecColors.surfaceAlt,
      onSecondaryContainer: SpecColors.navy,
      tertiary: SpecColors.success,
      onTertiary: Colors.white,
      tertiaryContainer: SpecColors.successBg,
      onTertiaryContainer: SpecColors.success,
      error: SpecColors.emergency,
      onError: Colors.white,
      errorContainer: SpecColors.emergencyBg,
      onErrorContainer: SpecColors.emergencyDark,
      surface: SpecColors.surface,
      onSurface: SpecColors.ink,
      surfaceContainerHighest: SpecColors.surfaceAlt,
      onSurfaceVariant: SpecColors.inkMuted,
      outline: SpecColors.outlineStrong,
      outlineVariant: SpecColors.outline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: SpecColors.canvas,
      fontFamily: specBodyFont,
      textTheme: _buildTextTheme(SpecColors.ink, SpecColors.inkMuted),
      appBarTheme: const AppBarTheme(
        backgroundColor: SpecColors.surface,
        foregroundColor: SpecColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: SpecColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SpecColors.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SpecColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SpecColors.outlineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SpecColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SpecColors.tealPrimary, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SpecColors.surface,
        indicatorColor: SpecColors.tealSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontFamily: specMonoFont,
            fontSize: 10.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? SpecColors.tealPrimary
                : SpecColors.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? SpecColors.tealPrimary
                : SpecColors.inkMuted,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: SpecColors.outline),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SpecColors.tealPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: specBodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SpecColors.navy,
          side: const BorderSide(color: SpecColors.outlineStrong),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: specBodyFont,
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }

  static ThemeData dark() {
    const onBg = Color(0xFFE8F1F5);
    const onMuted = Color(0xFF9FB8C7);
    const scheme = ColorScheme.dark(
      primary: SpecColors.tealBright,
      onPrimary: SpecColors.navyDeep,
      primaryContainer: Color(0xFF0E3F47),
      onPrimaryContainer: Color(0xFFCCFBF1),
      secondary: Color(0xFF8BBCD4),
      onSecondary: SpecColors.navyDeep,
      secondaryContainer: SpecColors.darkSurfaceHigh,
      onSecondaryContainer: Color(0xFFE1EEF5),
      tertiary: Color(0xFF34D399),
      onTertiary: Color(0xFF022C22),
      tertiaryContainer: Color(0xFF083B2C),
      onTertiaryContainer: Color(0xFFBBF7D0),
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF5C1520),
      onErrorContainer: Color(0xFFFEE2E2),
      surface: SpecColors.darkSurface,
      onSurface: onBg,
      surfaceContainerHighest: SpecColors.darkSurfaceHigh,
      onSurfaceVariant: onMuted,
      outline: Color(0xFF385A73),
      outlineVariant: SpecColors.darkOutline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: SpecColors.darkCanvas,
      fontFamily: specBodyFont,
      textTheme: _buildTextTheme(onBg, onMuted),
      appBarTheme: const AppBarTheme(
        backgroundColor: SpecColors.darkSurface,
        foregroundColor: onBg,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: SpecColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SpecColors.darkOutline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SpecColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF385A73)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SpecColors.darkOutline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SpecColors.tealBright, width: 1.8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SpecColors.darkSurface,
        indicatorColor: const Color(0xFF0E3F47),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontFamily: specMonoFont,
            fontSize: 10.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? SpecColors.tealBright
                : onMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? SpecColors.tealBright
                : onMuted,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: SpecColors.darkOutline),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SpecColors.tealBright,
          foregroundColor: SpecColors.navyDeep,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: specBodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onBg,
          side: const BorderSide(color: Color(0xFF385A73)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          minimumSize: const Size(0, 48),
          textStyle: const TextStyle(
            fontFamily: specBodyFont,
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}
