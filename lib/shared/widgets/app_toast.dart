// Port of src/components/Toast.tsx, expressed as a SnackBar so it rides the
// platform's own overlay and accessibility handling.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_text.dart';

enum ToastVariant { info, success, warning, error }

abstract final class AppToast {
  const AppToast._();

  /// Widest a toast is allowed to get. Past this it reads as a banner rather
  /// than a notification, and on tablets/desktop it would stretch edge to edge.
  static const double _maxWidth = 420;

  static void show(
    BuildContext context, {
    required String title,
    String? description,
    ToastVariant variant = ToastVariant.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    // Anchor bottom-right, matching the web app's `position: "bottom-right"`.
    // SnackBar has no alignment of its own — a floating one fills the width
    // minus its margin — so the gutter on the left does the positioning. On a
    // phone that gutter collapses to the base inset and the toast simply spans
    // the width, which is what you want at that size anyway.
    const inset = AppSpacing.s4;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final width = math.min(_maxWidth, screenWidth - inset * 2);
    final leftGutter = math.max(inset, screenWidth - width - inset);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          backgroundColor: AppColors.backgroundSurfaceRaised,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            left: leftGutter,
            right: inset,
            bottom: inset,
          ),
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
