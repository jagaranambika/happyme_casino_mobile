// Port of src/zds/Button.tsx — same variants and the same 4-step size scale
// (xs 32 · sm 40 · md 48 · lg 64).

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_text.dart';

enum AppButtonVariant { primary, secondary, ghost, accent, destructive, link }

enum AppButtonSize { xs, sm, md, lg }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.loading = false,
    this.fullWidth = false,
    this.icon,
    this.pill = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final bool fullWidth;
  final Widget? icon;

  /// The auth CTAs are all fully rounded in Figma; square-off is opt-in.
  final bool pill;

  bool get _disabled => onPressed == null || loading;

  double get _height => switch (size) {
        AppButtonSize.xs => 32,
        AppButtonSize.sm => 40,
        AppButtonSize.md => 48,
        AppButtonSize.lg => 64,
      };

  TextVariant get _textVariant => switch (size) {
        AppButtonSize.xs || AppButtonSize.sm => TextVariant.labelMd,
        AppButtonSize.md => TextVariant.bodyMd,
        AppButtonSize.lg => TextVariant.labelLg,
      };

  Color get _background => switch (variant) {
        AppButtonVariant.primary => _disabled
            ? AppColors.actionPrimaryDisabled
            : AppColors.actionPrimaryDefault,
        AppButtonVariant.secondary => AppColors.actionSecondaryDefault,
        AppButtonVariant.accent => AppColors.actionAccentDefault,
        AppButtonVariant.destructive => AppColors.actionDangerDefault,
        AppButtonVariant.ghost || AppButtonVariant.link => Colors.transparent,
      };

  Color get _foreground {
    if (_disabled && variant == AppButtonVariant.primary) {
      return AppColors.textDisabled;
    }
    return switch (variant) {
      AppButtonVariant.primary => AppColors.textOnBrand,
      AppButtonVariant.accent => AppColors.textOnAccent,
      AppButtonVariant.destructive => Colors.white,
      AppButtonVariant.link => AppColors.textLink,
      AppButtonVariant.secondary || AppButtonVariant.ghost =>
        AppColors.textPrimary,
    };
  }

  BorderSide? get _border => switch (variant) {
        AppButtonVariant.secondary =>
          const BorderSide(color: AppColors.borderStrong),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    if (variant == AppButtonVariant.link) {
      return _LinkButton(
        label: label,
        onPressed: _disabled ? null : onPressed,
        textVariant: _textVariant,
      );
    }

    final radius = BorderRadius.circular(pill ? AppRadius.full : AppRadius.xl);

    final child = loading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(_foreground),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                IconTheme(
                  data: IconThemeData(color: _foreground, size: 18),
                  child: icon!,
                ),
                const SizedBox(width: AppSpacing.s2),
              ],
              Flexible(
                child: AppText(
                  label,
                  variant: _textVariant,
                  weight: TextWeight.semibold,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: _height,
      child: Material(
        color: _background,
        // `shape` already carries the radius; Material asserts if both are set.
        clipBehavior: Clip.antiAlias,
        shape: _border == null
            ? RoundedRectangleBorder(borderRadius: radius)
            : RoundedRectangleBorder(borderRadius: radius, side: _border!),
        child: InkWell(
          onTap: _disabled ? null : onPressed,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s5),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: _foreground),
                child: IconTheme(
                  data: IconThemeData(color: _foreground),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.label,
    required this.onPressed,
    required this.textVariant,
  });

  final String label;
  final VoidCallback? onPressed;
  final TextVariant textVariant;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.brLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s1,
            vertical: AppSpacing.s1,
          ),
          child: AppText(
            label,
            variant: textVariant,
            color: TextColorToken.link,
            weight: TextWeight.semibold,
          ),
        ),
      );
}
