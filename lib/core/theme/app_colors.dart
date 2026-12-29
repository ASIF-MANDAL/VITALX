import 'package:flutter/material.dart';

/// Brand constants that never change between themes.
class Vx {
  static const Color lime = Color(0xFFC6FF4D);
  static const Color limeBright = Color(0xFFE2FF8F);
  static const Color limeDeep = Color(0xFF9BE01F);
  static const Color ink = Color(0xFF0A0F03);
  static const Color black = Color(0xFF08090D);
  static const Color charcoal = Color(0xFF101218);
  static const Color amber = Color(0xFFFFA63D);
  static const Color cyan = Color(0xFF5CE1FF);
  static const Color violet = Color(0xFFB39CFF);
  static const Color rose = Color(0xFFFF6B7A);
  static const Color ember = Color(0xFFFF8A3D);
}

/// Theme-aware palette injected through [ThemeData.extensions].
@immutable
class VxColors extends ThemeExtension<VxColors> {
  const VxColors({
    required this.bg,
    required this.bgAlt,
    required this.surface,
    required this.surfaceHigh,
    required this.surfaceHigher,
    required this.stroke,
    required this.strokeStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.lime,
    required this.limeInk,
    required this.onLime,
    required this.amber,
    required this.cyan,
    required this.violet,
    required this.danger,
    required this.glassTint,
    required this.glassHighlight,
    required this.navBg,
    required this.shadow,
    required this.isDark,
  });

  final Color bg;
  final Color bgAlt;
  final Color surface;
  final Color surfaceHigh;
  final Color surfaceHigher;
  final Color stroke;
  final Color strokeStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color lime;
  final Color limeInk;
  final Color onLime;
  final Color amber;
  final Color cyan;
  final Color violet;
  final Color danger;
  final Color glassTint;
  final Color glassHighlight;
  final Color navBg;
  final Color shadow;
  final bool isDark;

  static const dark = VxColors(
    bg: Color(0xFF08090D),
    bgAlt: Color(0xFF0C0E13),
    surface: Color(0xFF111420),
    surfaceHigh: Color(0xFF181C28),
    surfaceHigher: Color(0xFF222736),
    stroke: Color(0x14FFFFFF),
    strokeStrong: Color(0x2BFFFFFF),
    textPrimary: Color(0xFFF4F6EF),
    textSecondary: Color(0xFF9CA3B2),
    textTertiary: Color(0xFF626A7A),
    lime: Vx.lime,
    limeInk: Vx.lime,
    onLime: Color(0xFF0A0F03),
    amber: Vx.amber,
    cyan: Vx.cyan,
    violet: Vx.violet,
    danger: Vx.rose,
    glassTint: Color(0xFF151925),
    glassHighlight: Color(0x14FFFFFF),
    navBg: Color(0xFF11141D),
    shadow: Color(0xFF000000),
    isDark: true,
  );

  static const light = VxColors(
    bg: Color(0xFFF3F5EE),
    bgAlt: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFECEFE5),
    surfaceHigher: Color(0xFFDFE4D5),
    stroke: Color(0x14000000),
    strokeStrong: Color(0x29000000),
    textPrimary: Color(0xFF0B0E09),
    textSecondary: Color(0xFF5E655F),
    textTertiary: Color(0xFF8E958E),
    lime: Color(0xFFC6FF4D),
    limeInk: Color(0xFF44730A),
    onLime: Color(0xFF0A0F03),
    amber: Color(0xFFE8891A),
    cyan: Color(0xFF0B9DBF),
    violet: Color(0xFF6C52D9),
    danger: Color(0xFFD93B4B),
    glassTint: Color(0xFFFFFFFF),
    glassHighlight: Color(0xB3FFFFFF),
    navBg: Color(0xFFFFFFFF),
    shadow: Color(0xFF1B2410),
    isDark: false,
  );

  @override
  VxColors copyWith({
    Color? bg,
    Color? bgAlt,
    Color? surface,
    Color? surfaceHigh,
    Color? surfaceHigher,
    Color? stroke,
    Color? strokeStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? lime,
    Color? limeInk,
    Color? onLime,
    Color? amber,
    Color? cyan,
    Color? violet,
    Color? danger,
    Color? glassTint,
    Color? glassHighlight,
    Color? navBg,
    Color? shadow,
    bool? isDark,
  }) {
    return VxColors(
      bg: bg ?? this.bg,
      bgAlt: bgAlt ?? this.bgAlt,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      surfaceHigher: surfaceHigher ?? this.surfaceHigher,
      stroke: stroke ?? this.stroke,
      strokeStrong: strokeStrong ?? this.strokeStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      lime: lime ?? this.lime,
      limeInk: limeInk ?? this.limeInk,
      onLime: onLime ?? this.onLime,
      amber: amber ?? this.amber,
      cyan: cyan ?? this.cyan,
      violet: violet ?? this.violet,
      danger: danger ?? this.danger,
      glassTint: glassTint ?? this.glassTint,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      navBg: navBg ?? this.navBg,
      shadow: shadow ?? this.shadow,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  VxColors lerp(ThemeExtension<VxColors>? other, double t) {
    if (other is! VxColors) return this;
    return VxColors(
      bg: Color.lerp(bg, other.bg, t)!,
      bgAlt: Color.lerp(bgAlt, other.bgAlt, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      surfaceHigher: Color.lerp(surfaceHigher, other.surfaceHigher, t)!,
      stroke: Color.lerp(stroke, other.stroke, t)!,
      strokeStrong: Color.lerp(strokeStrong, other.strokeStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      lime: Color.lerp(lime, other.lime, t)!,
      limeInk: Color.lerp(limeInk, other.limeInk, t)!,
      onLime: Color.lerp(onLime, other.onLime, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      cyan: Color.lerp(cyan, other.cyan, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      glassHighlight: Color.lerp(glassHighlight, other.glassHighlight, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension VxContext on BuildContext {
  VxColors get c => Theme.of(this).extension<VxColors>() ?? VxColors.dark;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  TextTheme get t => Theme.of(this).textTheme;
}

/// Common gradients used across the app.
class VxGradients {
  static const lime = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE4FF9B), Vx.lime, Color(0xFFA9E62E)],
  );

  static const limeButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDDFF85), Color(0xFFC6FF4D), Color(0xFFADEB2F)],
  );

  static const glassDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x1FFFFFFF), Color(0x08FFFFFF)],
  );

  static const heroFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x0008090D), Color(0x9908090D), Color(0xFF08090D)],
    stops: [0.0, 0.55, 1.0],
  );

  static const heroFadeLeft = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xF208090D), Color(0x9908090D), Color(0x0008090D)],
    stops: [0.0, 0.5, 1.0],
  );
}
