// Port of src/components/Tag.tsx — a small pill used for promo flags such as
// "10% More Coins" on the lobby hero.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_text.dart';

enum TagVariant { gold, brand, neutral }

class AppTag extends StatelessWidget {
  const AppTag({super.key, required this.label, this.variant = TagVariant.gold, this.leading});

  final String label;
  final TagVariant variant;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: AppRadius.brFull,
        border: Border.all(color: _border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: AppSpacing.s1),
          ],
          AppText(
            label,
            variant: TextVariant.labelSm,
            weight: TextWeight.bold,
            color: _text,
          ),
        ],
      ),
    );
  }

  Color get _background => switch (variant) {
        TagVariant.gold => AppColors.backgroundAccentAlpha16,
        TagVariant.brand => AppColors.backgroundBrandAlpha16,
        TagVariant.neutral => AppColors.backgroundSurfaceRaised,
      };

  Color get _border => switch (variant) {
        TagVariant.gold => AppColors.feedbackWarningBorder,
        TagVariant.brand => AppColors.borderBrandAlpha16,
        TagVariant.neutral => AppColors.borderDefault,
      };

  TextColorToken get _text => switch (variant) {
        TagVariant.gold => TextColorToken.accent,
        TagVariant.brand => TextColorToken.brand,
        TagVariant.neutral => TextColorToken.secondary,
      };
}
