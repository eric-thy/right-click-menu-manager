import 'package:flutter/material.dart';

class AppColors {
  static bool _dark = false;
  static Color _accent = const Color(0xFF0078F5);

  static void configure({required bool dark, required Color accent}) {
    _dark = dark;
    _accent = accent;
  }

  static Color get background =>
      _dark ? const Color(0xFF101114) : const Color(0xFFF0EFF2);
  static Color get sidebar =>
      _dark ? const Color(0xFF141619) : const Color(0xFFE6E5E9);
  static Color get sidebarSelected =>
      _dark ? const Color(0xFF292C33) : const Color(0xFFD6D5DB);
  static Color get card =>
      _dark ? const Color(0xFF1A1C20) : const Color(0xFFFFFFFF);
  static Color get cardMuted =>
      _dark ? const Color(0xFF202227) : const Color(0xFFF1F0F3);
  static Color get border =>
      _dark ? const Color(0xFF2D3037) : const Color(0xFFDCDBE1);
  static Color get text =>
      _dark ? const Color(0xFFF3F4F6) : const Color(0xFF191C23);
  static Color get textSecondary =>
      _dark ? const Color(0xFFA8AEB8) : const Color(0xFF474D5E);
  static Color get textTertiary =>
      _dark ? const Color(0xFF959CA9) : const Color(0xFF686E7D);
  static Color get accent => _accent;
  static Color get accentSoft => Color.alphaBlend(
        _accent.withValues(alpha: _dark ? 0.22 : 0.10),
        _dark ? card : Colors.white,
      );
  static Color get green =>
      _dark ? const Color(0xFF4BC58D) : const Color(0xFF12845A);
  static Color get greenSoft => Color.alphaBlend(
        green.withValues(alpha: _dark ? 0.16 : 0.10),
        _dark ? card : Colors.white,
      );
  static Color get amber =>
      _dark ? const Color(0xFFE2A64B) : const Color(0xFFC47A16);
  static Color get amberSoft => Color.alphaBlend(
        amber.withValues(alpha: _dark ? 0.16 : 0.10),
        _dark ? card : Colors.white,
      );
  static Color get red =>
      _dark ? const Color(0xFFE07A7A) : const Color(0xFFD35757);
  static Color get redSoft => Color.alphaBlend(
        red.withValues(alpha: _dark ? 0.16 : 0.10),
        _dark ? card : Colors.white,
      );
  static Color get purple =>
      _dark ? const Color(0xFFA28BFF) : const Color(0xFF7B61E8);
  static Color get purpleSoft => Color.alphaBlend(
        purple.withValues(alpha: _dark ? 0.16 : 0.10),
        _dark ? card : Colors.white,
      );
  static Color get teal =>
      _dark ? const Color(0xFF46C3BE) : const Color(0xFF2A9D9A);
  static Color get tealSoft => Color.alphaBlend(
        teal.withValues(alpha: _dark ? 0.16 : 0.10),
        _dark ? card : Colors.white,
      );
}

class AppTheme {
  static List<String> get _fallback =>
      const ['Microsoft YaHei', 'Segoe UI'];

  static ThemeData build({
    required bool dark,
    required Color accent,
    String fontFamily = 'Microsoft YaHei UI',
  }) {
    AppColors.configure(dark: dark, accent: accent);
    final brightness = dark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.accent,
      onPrimary: ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
          ? Colors.white
          : Colors.black87,
      primaryContainer: AppColors.accentSoft,
      onPrimaryContainer: AppColors.accent,
      secondary: AppColors.purple,
      onSecondary: Colors.white,
      error: AppColors.red,
      onError: Colors.white,
      surface: AppColors.card,
      onSurface: AppColors.text,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: fontFamily,
      fontFamilyFallback: _fallback,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    final textTheme = base.textTheme
        .copyWith(
          displaySmall: TextStyle(
            fontSize: 29,
            height: 1.18,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.7,
          ),
          headlineSmall: TextStyle(
            fontSize: 25,
            height: 1.2,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
          titleLarge: TextStyle(
            fontSize: 17,
            height: 1.3,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
          titleMedium: TextStyle(
            fontSize: 14,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            fontSize: 13,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(fontSize: 14, height: 1.55),
          bodyMedium: TextStyle(fontSize: 13, height: 1.55),
          bodySmall: TextStyle(fontSize: 12, height: 1.5),
          labelLarge: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.1,
          ),
          labelSmall: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
          ),
        )
        .apply(
          fontFamily: fontFamily,
          fontFamilyFallback: _fallback,
          bodyColor: AppColors.text,
          displayColor: AppColors.text,
        );

    return base.copyWith(
      textTheme: textTheme,
      dividerColor: AppColors.border,
      splashFactory: InkRipple.splashFactory,
      iconTheme: IconThemeData(color: AppColors.textSecondary, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.accent;
          return AppColors.border;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return Colors.white;
        }),
        thumbIcon: WidgetStateProperty.all(null),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardMuted,
        isDense: true,
        contentPadding:
            EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: TextStyle(
          color: AppColors.textTertiary,
          fontSize: 12.5,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.accent, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          backgroundColor: AppColors.card,
          side: BorderSide(color: AppColors.border),
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF26282D),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12.5,
          color: Colors.white,
          height: 1.4,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        insetPadding: EdgeInsets.all(20),
        elevation: 8,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: Color(0xFF2B2D31),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontSize: 11,
        ),
        waitDuration: Duration(milliseconds: 450),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 20,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.accent,
        linearTrackColor: AppColors.border,
      ),
    );
  }

  static BoxDecoration surface({
    double radius = 18,
    Color? color,
    bool border = true,
  }) {
    return BoxDecoration(
      color: color ?? AppColors.card,
      borderRadius: BorderRadius.circular(radius),
      border: border ? Border.all(color: AppColors.border) : null,
      boxShadow: [
        BoxShadow(
          color: AppColors._dark ? const Color(0x31000000) : const Color(0x100E1424),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
        BoxShadow(
          color: const Color(0x080F172A),
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ],
    );
  }
}

String formatNumber(int value) {
  if (value >= 10000) return '${(value / 10000).toStringAsFixed(1)}万';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}k';
  return '$value';
}
