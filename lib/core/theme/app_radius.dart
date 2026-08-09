// radius/* and size/* tokens from the web app's src/index.css.

import 'package:flutter/material.dart';

abstract final class AppRadius {
  const AppRadius._();

  static const double none = 0;
  static const double xs = 2;
  static const double sm = 4;
  static const double md = 6;
  static const double lg = 8;
  static const double xl = 12;
  static const double xxl = 16; // --radius-2xl
  static const double xxxl = 20; // --radius-3xl
  static const double x4l = 24; // --radius-4xl
  static const double x5l = 32; // --radius-5xl
  static const double full = 9999;

  static const BorderRadius brLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius brXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius brXxl = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius brFull = BorderRadius.all(Radius.circular(full));
}

/// size/* scale — 1rem = 16px, matching Tailwind's default root font size.
abstract final class AppSpacing {
  const AppSpacing._();

  static const double s0 = 0;
  static const double s1 = 4;
  static const double s1_5 = 6;
  static const double s2 = 8;
  static const double s2_5 = 10;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;
  static const double s12 = 48;
  static const double s14 = 56;
  static const double s16 = 64;
}
