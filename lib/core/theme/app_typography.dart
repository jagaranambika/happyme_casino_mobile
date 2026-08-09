// Type scale ported from the web app's tailwind.config.js `fontSize` map, which
// itself maps 1-to-1 onto the Figma text styles. Names match the `Text` component's
// `variant` prop: `body-md` → [AppTypography.bodyMd].
//
// CSS px map to Flutter logical pixels 1:1, so the numbers are carried over as-is.
// `height` is a multiplier in Flutter, so it is lineHeight / fontSize.

import 'package:flutter/material.dart';

abstract final class AppTypography {
  const AppTypography._();

  /// Null lets Flutter fall back to the platform default. Set this to
  /// 'GoogleSans' once the licensed font files are added to pubspec.yaml.
  static const String? fontFamily = null;

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight semibold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static const double _tight = -0.4;
  static const double _normal = 0;
  static const double _widest = 1.6;

  static TextStyle _s(double size, double lineHeight, double spacing) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        height: lineHeight / size,
        letterSpacing: spacing,
        fontWeight: regular,
      );

  // ── Display (letter-spacing/tight) ──
  static final TextStyle display2xl = _s(72, 80, _tight);
  static final TextStyle displayXl = _s(56, 64, _tight);
  static final TextStyle displayLg = _s(48, 56, _tight);

  // ── Heading (letter-spacing/normal) ──
  static final TextStyle headingH1 = _s(36, 40, _normal);
  static final TextStyle headingH2 = _s(30, 36, _normal);
  static final TextStyle headingH3 = _s(24, 32, _normal);
  static final TextStyle headingH4 = _s(20, 28, _normal);
  static final TextStyle headingH5 = _s(18, 28, _normal);
  static final TextStyle headingH6 = _s(16, 24, _normal);

  // ── Body ──
  static final TextStyle bodyLg = _s(18, 28, _normal);
  static final TextStyle bodyMd = _s(16, 24, _normal);
  static final TextStyle bodySm = _s(14, 20, _normal);
  static final TextStyle bodyXs = _s(12, 16, _normal);

  // ── Label ──
  static final TextStyle labelLg = _s(18, 28, _normal);
  static final TextStyle labelMd = _s(14, 20, _normal);
  static final TextStyle labelSm = _s(12, 16, _normal);
  static final TextStyle labelXs = _s(11, 16, _normal);

  // ── Caption / Overline / Placeholder ──
  static final TextStyle caption = _s(12, 16, _normal);
  static final TextStyle overline = _s(12, 16, _widest);
  static final TextStyle placeholder = _s(16, 24, _normal);
}
