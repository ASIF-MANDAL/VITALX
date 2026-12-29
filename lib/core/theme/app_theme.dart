import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

class AppTheme {
  static ThemeData get dark => _build(VxColors.dark, Brightness.dark);
  static ThemeData get light => _build(VxColors.light, Brightness.light);

  static TextTheme _textTheme(VxColors c) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Sora',
        fontSize: 54,
        height: 1.02,
        fontWeight: FontWeight.w800,
        letterSpacing: -2.2,
        color: c.textPrimary,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Sora',
        fontSize: 42,
        height: 1.04,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.8,
        color: c.textPrimary,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Sora',
        fontSize: 34,
        height: 1.08,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        color: c.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Sora',
        fontSize: 28,
        height: 1.12,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: c.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Sora',
        fontSize: 23,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: c.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Sora',
        fontSize: 19,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: c.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Sora',
        fontSize: 17,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: c.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 15,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: c.textPrimary,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 13,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: c.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 15.5,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: c.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 13.5,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: c.textSecondary,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 12,
        height: 1.45,
        fontWeight: FontWeight.w500,
        color: c.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 14,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: c.textPrimary,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: c.textPrimary,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 10.5,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
        color: c.textSecondary,
      ),
    );
  }

  static ThemeData _build(VxColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.lime,
      onPrimary: c.onLime,
      secondary: c.cyan,
      onSecondary: c.onLime,
      error: c.danger,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.textPrimary,
      surfaceContainerHighest: c.surfaceHigh,
      onSurfaceVariant: c.textSecondary,
      outline: c.strokeStrong,
      outlineVariant: c.stroke,
      shadow: c.shadow,
      scrim: Colors.black,
      inverseSurface: c.textPrimary,
      onInverseSurface: c.bg,
      inversePrimary: c.limeInk,
      surfaceTint: Colors.transparent,
    );

    final text = _textTheme(c);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      fontFamily: 'Manrope',
      textTheme: text,
      primaryTextTheme: text,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      dividerTheme: DividerThemeData(color: c.stroke, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: c.textPrimary, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
            : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        iconTheme: IconThemeData(color: c.textPrimary),
        titleTextStyle: text.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceHigh,
        isDense: true,
        hintStyle: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: c.textTertiary,
        ),
        labelStyle: TextStyle(color: c.textSecondary, fontWeight: FontWeight.w600),
        prefixIconColor: c.textTertiary,
        suffixIconColor: c.textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c.stroke),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c.lime.withValues(alpha: 0.7), width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c.danger, width: 1.4),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.lime,
        selectionColor: c.lime.withValues(alpha: 0.3),
        selectionHandleColor: c.lime,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.isDark ? const Color(0xFF1E2330) : const Color(0xFF14171F),
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentTextStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bgAlt,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.bgAlt,
        modalBarrierColor: Colors.black.withValues(alpha: 0.65),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        showDragHandle: false,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.bgAlt,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.lime,
          foregroundColor: c.onLime,
          minimumSize: const Size(0, 56),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.limeInk,
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.onLime : c.textTertiary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.lime : c.surfaceHigher,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.lime,
        inactiveTrackColor: c.surfaceHigher,
        thumbColor: c.lime,
        overlayColor: c.lime.withValues(alpha: 0.15),
        trackHeight: 5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9, elevation: 0),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.lime,
        linearTrackColor: c.surfaceHigher,
        circularTrackColor: c.surfaceHigher,
      ),
      extensions: [c],
    );
  }
}

/// Extra typographic helpers for the VITALX visual language.
class VxType {
  /// Small uppercase, wide-tracked label used above sections and on pills.
  static TextStyle overline(VxColors c, {Color? color, double size = 10.5, double spacing = 1.6}) {
    return TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      fontWeight: FontWeight.w800,
      letterSpacing: spacing,
      color: color ?? c.textSecondary,
      height: 1.1,
    );
  }

  /// Tabular, heavy numerals for stats and timers.
  static TextStyle numeric(
    VxColors c, {
    double size = 32,
    Color? color,
    FontWeight weight = FontWeight.w800,
    double spacing = -1.0,
  }) {
    return TextStyle(
      fontFamily: 'Sora',
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: 1.05,
      color: color ?? c.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
