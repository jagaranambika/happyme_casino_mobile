// Port of src/pages/components/ResetPassword.tsx, including the 4-bar strength
// meter.
//
// The token comes from the emailed link. On web that is a ?token= query param;
// on mobile the same link must be handled as a deep link (see README).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../shared/widgets/auth_layout.dart';
import '../providers/auth_providers.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _submitting = false;
  int _strength = 0;

  @override
  void initState() {
    super.initState();
    _password.addListener(() {
      final next = Validators.passwordStrength(_password.text);
      if (next != _strength) setState(() => _strength = next);
    });
  }

  @override
  void dispose() {
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String? get _token =>
      widget.token ?? ref.read(sessionStoreProvider).resetToken;

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final token = _token;
    if (token == null || token.isEmpty) {
      AppToast.show(
        context,
        title: 'Reset link required',
        description:
            'Open the link from your reset email to choose a new password.',
        variant: ToastVariant.error,
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      await ref.read(authRepositoryProvider).commitPasswordReset(
            token: token,
            password: _password.text,
          );
      if (!mounted) return;
      context.go(AppRoutes.resetSuccess);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Reset failed',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppText(
              'Create new password',
              variant: TextVariant.headingH2,
              weight: TextWeight.bold,
            ),
            const SizedBox(height: AppSpacing.s1_5),
            const AppText(
              'Choose a strong password.',
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
            ),
            const SizedBox(height: AppSpacing.s8),

            AppTextField(
              label: 'New password',
              controller: _password,
              hintText: 'Enter a new password',
              required: true,
              obscure: true,
              leadingIcon: Icons.lock_outline,
              validator: Validators.newPassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: AppSpacing.s3),
            _StrengthMeter(strength: _strength),
            const SizedBox(height: AppSpacing.s5),

            AppTextField(
              label: 'Confirm password',
              controller: _confirmPassword,
              hintText: 'Re-enter your new password',
              required: true,
              obscure: true,
              leadingIcon: Icons.lock_outline,
              validator: (v) => Validators.confirmPassword(v, _password.text),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.s8),

            AppButton(
              label: _submitting ? 'Saving…' : 'Reset Password',
              fullWidth: true,
              loading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Four bars filled by strength 0–4, using the same colour ramp as web.
class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.strength});

  final int strength;

  static const List<Color> _ramp = [
    AppColors.backgroundSurfaceRaised,
    AppColors.feedbackErrorBgBold,
    AppColors.yellow500,
    AppColors.green400,
    AppColors.green500,
  ];

  static const List<String> _labels = [
    '',
    'Weak',
    'Fair',
    'Good',
    'Strong',
  ];

  @override
  Widget build(BuildContext context) {
    final active = _ramp[strength.clamp(0, 4)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (i) {
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: i == 3 ? 0 : AppSpacing.s1),
                decoration: BoxDecoration(
                  color: i < strength
                      ? active
                      : AppColors.backgroundSurfaceRaised,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            );
          }),
        ),
        if (strength > 0) ...[
          const SizedBox(height: AppSpacing.s2),
          AppText(
            _labels[strength.clamp(0, 4)],
            variant: TextVariant.bodyXs,
            color: TextColorToken.secondary,
          ),
        ],
      ],
    );
  }
}
