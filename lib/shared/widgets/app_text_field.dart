// Port of src/zds/FormInput.tsx — label above, leading icon, error text below,
// and a password variant with a reveal toggle.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_typography.dart';
import 'app_text.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.validator,
    this.keyboardType,
    this.obscure = false,
    this.required = false,
    this.leadingIcon,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofillHints,
    this.enabled = true,
    this.maxLength,
    this.maxLines = 1,
    this.hint,
    this.optional = false,
    this.trailing,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscure;
  final bool required;
  final IconData? leadingIcon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final int? maxLength;

  /// >1 turns the field into a textarea (the support request description).
  final int maxLines;

  /// Helper line under the field, e.g. "Visible to other players".
  final String? hint;

  /// Renders an "(optional)" suffix beside the label, as FormInput does.
  final bool optional;

  /// Trailing adornment — the lock on the read-only verified fields.
  final Widget? trailing;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    const contentStyleColor = AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppText(
              widget.label,
              variant: TextVariant.labelMd,
              weight: TextWeight.semibold,
            ),
            if (widget.required)
              const AppText(
                ' *',
                variant: TextVariant.labelMd,
                color: TextColorToken.error,
              ),
            if (widget.optional)
              const AppText(
                ' (optional)',
                variant: TextVariant.labelSm,
                color: TextColorToken.tertiary,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          obscureText: _hidden,
          enabled: widget.enabled,
          maxLength: widget.maxLength,
          maxLines: widget.obscure ? 1 : widget.maxLines,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          autofillHints: widget.autofillHints,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppTypography.bodyMd.copyWith(color: contentStyleColor),
          cursorColor: AppColors.borderFocus,
          decoration: InputDecoration(
            counterText: '',
            hintText: widget.hintText,
            hintStyle: AppTypography.bodyMd.copyWith(
              color: AppColors.textTertiary,
            ),
            filled: true,
            fillColor: AppColors.backgroundSurfaceSunken,
            prefixIcon: widget.leadingIcon == null
                ? null
                : Icon(
                    widget.leadingIcon,
                    size: 18,
                    color: AppColors.iconTertiary,
                  ),
            suffixIcon: widget.trailing ??
                (widget.obscure
                ? IconButton(
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                      color: AppColors.iconTertiary,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                    tooltip: _hidden ? 'Show password' : 'Hide password',
                  )
                : null),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s4,
            ),
            errorStyle: AppTypography.bodySm.copyWith(
              color: AppColors.feedbackErrorText,
            ),
            enabledBorder: _border(AppColors.borderDefault),
            focusedBorder: _border(AppColors.borderFocus, width: 2),
            errorBorder: _border(AppColors.feedbackErrorBorder),
            focusedErrorBorder: _border(AppColors.feedbackErrorBorder, width: 2),
            disabledBorder: _border(AppColors.borderSubtle),
          ),
        ),
        if (widget.hint != null) ...[
          const SizedBox(height: AppSpacing.s1),
          AppText(
            widget.hint!,
            variant: TextVariant.bodyXs,
            color: TextColorToken.tertiary,
          ),
        ],
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: AppRadius.brXl,
        borderSide: BorderSide(color: color, width: width),
      );
}
