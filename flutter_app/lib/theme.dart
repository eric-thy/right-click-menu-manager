import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFF2F3F5);
  static const sidebar = Color(0xFFEDEFF2);
  static const sidebarSelected = Color(0xFFE1E4E9);
  static const card = Color(0xFFFFFFFF);
  static const cardMuted = Color(0xFFF7F8FA);
  static const border = Color(0xFFE5E7EB);
  static const text = Color(0xFF1D1F23);
  static const textSecondary = Color(0xFF6F747C);
  static const textTertiary = Color(0xFF9AA0A8);
  static const accent = Color(0xFF3F6BF3);
  static const accentSoft = Color(0xFFEAF0FF);
  static const green = Color(0xFF1F9D68);
  static const greenSoft = Color(0xFFE8F7F0);
  static const amber = Color(0xFFC47A16);
  static const amberSoft = Color(0xFFFBF1E1);
  static const red = Color(0xFFD35757);
  static const redSoft = Color(0xFFFBEAEA);
  static const purple = Color(0xFF7B61E8);
  static const purpleSoft = Color(0xFFF0EDFF);
  static const teal = Color(0xFF2A9D9A);
  static const tealSoft = Color(0xFFE6F6F5);
}

class AppTheme {
  static const String _font = 'Microsoft YaHei UI';
  static const List<String> _fallback = ['Microsoft YaHei', 'Segoe UI'];

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        onPrimary: Colors.white,
        primaryContainer: AppColors.accentSoft,
        onPrimaryContainer: AppColors.accent,
        secondary: AppColors.purple,
        onSecondary: Colors.white,
        surface: AppColors.card,
        onSurface: AppColors.text,
        error: AppColors.red,
        onError: Colors.white,
        outline: AppColors.border,
        outlineVariant: AppColors.border,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: _font,
      fontFamilyFallback: _fallback,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    final textTheme = base.textTheme
        .apply(
          fontFamily: _font,
          fontFamilyFallback: _fallback,
          bodyColor: AppColors.text,
          displayColor: AppColors.text,
        )
        .copyWith(
          displaySmall: const TextStyle(
            fontSize: 29,
            height: 1.18,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.7,
          ),
          headlineSmall: const TextStyle(
            fontSize: 23,
            height: 1.2,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
          titleLarge: const TextStyle(
            fontSize: 17,
            height: 1.3,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
          titleMedium: const TextStyle(
            fontSize: 14,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: const TextStyle(
            fontSize: 13,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: const TextStyle(fontSize: 14, height: 1.55),
          bodyMedium: const TextStyle(fontSize: 13, height: 1.55),
          bodySmall: const TextStyle(fontSize: 12, height: 1.5),
          labelLarge: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          labelMedium: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.1,
          ),
          labelSmall: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        )
        .apply(
          bodyColor: AppColors.text,
          displayColor: AppColors.text,
        );

    return base.copyWith(
      textTheme: textTheme,
      dividerColor: AppColors.border,
      splashFactory: InkRipple.splashFactory,
      iconTheme: const IconThemeData(color: AppColors.textSecondary, size: 20),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.accent;
          return const Color(0xFFD8DCE2);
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
        fillColor: const Color(0xFFEAECEF),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: const TextStyle(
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
          borderSide: const BorderSide(color: AppColors.accent, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.text,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: _font,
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
          side: const BorderSide(color: AppColors.border),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          textStyle: const TextStyle(
            fontFamily: _font,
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
          textStyle: const TextStyle(
            fontFamily: _font,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF26282D),
        contentTextStyle: const TextStyle(
          fontFamily: _font,
          fontSize: 12.5,
          color: Colors.white,
          height: 1.4,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        insetPadding: const EdgeInsets.all(20),
        elevation: 8,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF2B2D31),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontFamily: _font,
          color: Colors.white,
          fontSize: 11,
        ),
        waitDuration: const Duration(milliseconds: 450),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 20,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accent,
        linearTrackColor: Color(0xFFE6E9EE),
      ),
    );
  }

  static BoxDecoration surface({
    double radius = 18,
    Color color = AppColors.card,
    bool border = true,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: border ? Border.all(color: AppColors.border) : null,
      boxShadow: const [
        BoxShadow(
          color: Color(0x07000000),
          blurRadius: 18,
          offset: Offset(0, 5),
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
