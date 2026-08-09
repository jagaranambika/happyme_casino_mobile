// Port of src/pages/components/Signup.tsx.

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
import '../../../../shared/widgets/social_auth_row.dart';
import '../providers/auth_providers.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key, this.referralCode});

  /// Deep-linked via ?ref= — pre-fills and auto-expands the promo field.
  final String? referralCode;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _account = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  late final TextEditingController _referral =
      TextEditingController(text: widget.referralCode ?? '');

  late bool _hasPromoCode = (widget.referralCode ?? '').isNotEmpty;
  bool _acceptedTerms = false;
  bool _confirmedAge = false;
  bool _submitting = false;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _referral.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_acceptedTerms || !_confirmedAge) {
      AppToast.show(
        context,
        title: 'Almost there',
        description: 'Please accept the terms and confirm you are 18 or older.',
        variant: ToastVariant.warning,
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final result = await ref.read(authRepositoryProvider).register(
            account: _account.text.trim(),
            password: _password.text,
            referralCode: _hasPromoCode ? _referral.text : null,
          );

      if (!mounted) return;
      ref.read(sessionStoreProvider).pendingAccount = result.email;
      context.go('${AppRoutes.emailSent}?type=registration');
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Registration failed',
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
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppText(
            'Already have an account?',
            variant: TextVariant.bodyMd,
            weight: TextWeight.semibold,
          ),
          const SizedBox(width: AppSpacing.s2),
          AppButton(
            label: 'Sign In',
            variant: AppButtonVariant.link,
            size: AppButtonSize.sm,
            onPressed: () => context.go(AppRoutes.login),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppText(
              'Create your account',
              variant: TextVariant.headingH1,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s1),
            const AppText(
              'Join free and start playing in minutes.',
              variant: TextVariant.bodyMd,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s8),

            const SocialAuthRow(),
            const SizedBox(height: AppSpacing.s8),

            AppTextField(
              label: 'Email',
              controller: _account,
              hintText: 'Your email address',
              required: true,
              keyboardType: TextInputType.emailAddress,
              leadingIcon: Icons.mail_outline,
              validator: Validators.email,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: AppSpacing.s5),
            AppTextField(
              label: 'Password',
              controller: _password,
              hintText: 'Create a password',
              required: true,
              obscure: true,
              leadingIcon: Icons.lock_outline,
              validator: Validators.newPassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
            ),
            const SizedBox(height: AppSpacing.s5),
            AppTextField(
              label: 'Confirm password',
              controller: _confirmPassword,
              hintText: 'Re-enter your password',
              required: true,
              obscure: true,
              leadingIcon: Icons.lock_outline,
              validator: (v) => Validators.confirmPassword(v, _password.text),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.s5),

            // Promo code — collapsed by default, like the web toggle.
            _SwitchRow(
              label: 'I have a promo code',
              value: _hasPromoCode,
              onChanged: (v) => setState(() => _hasPromoCode = v),
            ),
            if (_hasPromoCode) ...[
              const SizedBox(height: AppSpacing.s3),
              AppTextField(
                label: 'Promo code',
                controller: _referral,
                hintText: 'Enter your code',
                leadingIcon: Icons.card_giftcard_outlined,
              ),
            ],
            const SizedBox(height: AppSpacing.s5),

            _CheckRow(
              value: _acceptedTerms,
              onChanged: (v) => setState(() => _acceptedTerms = v),
              label: 'I agree to the Terms & Conditions and Privacy Policy.',
            ),
            const SizedBox(height: AppSpacing.s3),
            _CheckRow(
              value: _confirmedAge,
              onChanged: (v) => setState(() => _confirmedAge = v),
              label: 'I confirm I am 18 years of age or older.',
            ),
            const SizedBox(height: AppSpacing.s8),

            AppButton(
              label: _submitting ? 'Creating account…' : 'Create Account',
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

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: AppText(
              label,
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: AppColors.green500,
            inactiveTrackColor: AppColors.borderDefault,
          ),
        ],
      );
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => onChanged(!value),
        borderRadius: AppRadius.brLg,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: value,
                onChanged: (v) => onChanged(v ?? false),
                side: const BorderSide(color: AppColors.borderStrong),
                activeColor: AppColors.actionPrimaryDefault,
                checkColor: AppColors.textOnBrand,
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AppText(
                  label,
                  variant: TextVariant.bodySm,
                  color: TextColorToken.secondary,
                ),
              ),
            ),
          ],
        ),
      );
}
