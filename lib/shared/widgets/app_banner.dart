// Port of src/components/Banner.tsx — used for the self-exclusion / restriction
// notice above the login form.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_text.dart';

enum BannerVariant { error, warning, info, success }

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.title,
    required this.message,
    this.variant = BannerVariant.error,
    this.action,
  });

  final String title;
  final String message;
  final BannerVariant variant;
  final Widget? action;

  Color get _background => switch (variant) {
        BannerVariant.error => AppColors.feedbackErrorBgSubtle,
        BannerVariant.warning => AppColors.feedbackWarningBgSubtle,
        BannerVariant.info => AppColors.feedbackInfoBgSubtle,
        BannerVariant.success => AppColors.feedbackSuccessBgSubtle,
      };

  Color get _border => switch (variant) {
        BannerVariant.error => AppColors.feedbackErrorBorder,
        BannerVariant.warning => AppColors.feedbackWarningBorder,
        BannerVariant.info => AppColors.feedbackInfoBorder,
        BannerVariant.success => AppColors.feedbackSuccessBorder,
      };

  Color get _icon => switch (variant) {
        BannerVariant.error => AppColors.feedbackErrorIcon,
        BannerVariant.warning => AppColors.feedbackWarningIcon,
        BannerVariant.info => AppColors.feedbackInfoIcon,
        BannerVariant.success => AppColors.feedbackSuccessIcon,
      };

  IconData get _glyph => switch (variant) {
        BannerVariant.error => Icons.error_outline,
        BannerVariant.warning => Icons.warning_amber_outlined,
        BannerVariant.info => Icons.info_outline,
        BannerVariant.success => Icons.check_circle_outline,
      };

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: _background,
          borderRadius: AppRadius.brXl,
          border: Border.all(color: _border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_glyph, size: 20, color: _icon),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    variant: TextVariant.labelMd,
                    weight: TextWeight.bold,
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  AppText(
                    message,
                    variant: TextVariant.bodySm,
                    color: TextColorToken.secondary,
                  ),
                  if (action != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}
