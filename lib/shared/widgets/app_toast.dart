// Port of src/components/Toast.tsx, expressed as a SnackBar so it rides the
// platform's own overlay and accessibility handling.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_text.dart';

enum ToastVariant { info, success, warning, error }

abstract final class AppToast {
  const AppToast._();

  static void show(
    BuildContext context, {
    required String title,
    String? description,
    ToastVariant variant = ToastVariant.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          backgroundColor: AppColors.backgroundSurfaceRaised,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(AppSpacing.s4),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.brXl,
            side: BorderSide(color: _border(variant)),
          ),
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_glyph(variant), size: 20, color: _iconColor(variant)),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      title,
                      variant: TextVariant.labelMd,
                      weight: TextWeight.bold,
                    ),
                    if (description != null && description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s1),
                      AppText(
                        description,
                        variant: TextVariant.bodySm,
                        color: TextColorToken.secondary,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

  static Color _border(ToastVariant v) => switch (v) {
        ToastVariant.success => AppColors.feedbackSuccessBorder,
        ToastVariant.warning => AppColors.feedbackWarningBorder,
        ToastVariant.error => AppColors.feedbackErrorBorder,
        ToastVariant.info => AppColors.feedbackInfoBorder,
      };

  static Color _iconColor(ToastVariant v) => switch (v) {
        ToastVariant.success => AppColors.feedbackSuccessIcon,
        ToastVariant.warning => AppColors.feedbackWarningIcon,
        ToastVariant.error => AppColors.feedbackErrorIcon,
        ToastVariant.info => AppColors.feedbackInfoIcon,
      };

  static IconData _glyph(ToastVariant v) => switch (v) {
        ToastVariant.success => Icons.check_circle_outline,
        ToastVariant.warning => Icons.warning_amber_outlined,
        ToastVariant.error => Icons.error_outline,
        ToastVariant.info => Icons.info_outline,
      };
}
