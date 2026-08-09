// Port of src/zds/Text.tsx — same variant / color / weight API.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum TextVariant {
  display2xl,
  displayXl,
  displayLg,
  headingH1,
  headingH2,
  headingH3,
  headingH4,
  headingH5,
  headingH6,
  bodyLg,
  bodyMd,
  bodySm,
  bodyXs,
  labelLg,
  labelMd,
  labelSm,
  labelXs,
  caption,
  overline,
}

enum TextColorToken {
  primary,
  secondary,
  tertiary,
  disabled,
  brand,
  accent,
  error,
  inverse,
  link,
  onAccent,
  onBrand,
  white,
}

enum TextWeight { regular, semibold, bold }

class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.variant = TextVariant.bodyMd,
    this.color = TextColorToken.primary,
    this.weight = TextWeight.regular,
    this.align,
    this.maxLines,
    this.overflow,
  });

  final String data;
  final TextVariant variant;
  final TextColorToken color;
  final TextWeight weight;
  final TextAlign? align;
  final int? maxLines;
  final TextOverflow? overflow;

  static TextStyle styleFor(
    TextVariant variant, {
    TextColorToken color = TextColorToken.primary,
    TextWeight weight = TextWeight.regular,
  }) =>
      _variantStyle(variant).copyWith(
        color: colorFor(color),
        fontWeight: _weight(weight),
      );

  static Color colorFor(TextColorToken token) => switch (token) {
        TextColorToken.primary => AppColors.textPrimary,
        TextColorToken.secondary => AppColors.textSecondary,
        TextColorToken.tertiary => AppColors.textTertiary,
        TextColorToken.disabled => AppColors.textDisabled,
        TextColorToken.brand => AppColors.textBrand,
        TextColorToken.accent => AppColors.textAccent,
        TextColorToken.error => AppColors.feedbackErrorText,
        TextColorToken.inverse => AppColors.textInverse,
        TextColorToken.link => AppColors.textLink,
        TextColorToken.onAccent => AppColors.textOnAccent,
        TextColorToken.onBrand => AppColors.textOnBrand,
        TextColorToken.white => Colors.white,
      };

  static TextStyle _variantStyle(TextVariant v) => switch (v) {
        TextVariant.display2xl => AppTypography.display2xl,
        TextVariant.displayXl => AppTypography.displayXl,
        TextVariant.displayLg => AppTypography.displayLg,
        TextVariant.headingH1 => AppTypography.headingH1,
        TextVariant.headingH2 => AppTypography.headingH2,
        TextVariant.headingH3 => AppTypography.headingH3,
        TextVariant.headingH4 => AppTypography.headingH4,
        TextVariant.headingH5 => AppTypography.headingH5,
        TextVariant.headingH6 => AppTypography.headingH6,
        TextVariant.bodyLg => AppTypography.bodyLg,
        TextVariant.bodyMd => AppTypography.bodyMd,
        TextVariant.bodySm => AppTypography.bodySm,
        TextVariant.bodyXs => AppTypography.bodyXs,
        TextVariant.labelLg => AppTypography.labelLg,
        TextVariant.labelMd => AppTypography.labelMd,
        TextVariant.labelSm => AppTypography.labelSm,
        TextVariant.labelXs => AppTypography.labelXs,
        TextVariant.caption => AppTypography.caption,
        TextVariant.overline => AppTypography.overline,
      };

  static FontWeight _weight(TextWeight w) => switch (w) {
        TextWeight.regular => AppTypography.regular,
        TextWeight.semibold => AppTypography.semibold,
        TextWeight.bold => AppTypography.bold,
      };

  @override
  Widget build(BuildContext context) => Text(
        data,
        textAlign: align,
        maxLines: maxLines,
        overflow: overflow,
        style: styleFor(variant, color: color, weight: weight),
      );
}
