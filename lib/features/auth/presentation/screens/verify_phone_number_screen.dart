// Port of src/pages/components/VerifyPhoneNumber.tsx.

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

class VerifyPhoneNumberScreen extends ConsumerStatefulWidget {
  const VerifyPhoneNumberScreen({super.key});

  @override
  ConsumerState<VerifyPhoneNumberScreen> createState() =>
      _VerifyPhoneNumberScreenState();
}

class _VerifyPhoneNumberScreenState
    extends ConsumerState<VerifyPhoneNumberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _agreed = false;
  bool _submitting = false;
  bool _codeSent = false;

  final _otpFormKey = GlobalKey<FormState>();
  final _otp = TextEditingController();

  @override
  void dispose() {
    _otp.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// Step 1 — send the SMS code.
  Future<void> _sendCode() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_agreed) {
      AppToast.show(
        context,
        title: 'Consent required',
        description: 'You must agree to the Terms and Conditions.',
        variant: ToastVariant.warning,
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(authRepositoryProvider).sendPhoneOtp(_phone.text);
      if (!mounted) return;
      setState(() => _codeSent = true);
      AppToast.show(
        context,
        title: 'Code sent',
        description: 'We sent a verification code to ${_phone.text.trim()}.',
        variant: ToastVariant.success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Could not send the code',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Step 2 — confirm it. On success the backend flips is_phone_verified, so
  /// the caller (a blocked game launch) can simply be retried.
  Future<void> _confirmCode() async {
    if (!(_otpFormKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      await ref.read(authRepositoryProvider).verifyPhoneOtp(
            phoneNumber: _phone.text,
            otp: _otp.text,
          );
      if (!mounted) return;

      // Refresh so is_phone_verified is current everywhere.
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (!mounted) return;

      AppToast.show(
        context,
        title: 'Phone verified',
        description: 'You can start playing now.',
        variant: ToastVariant.success,
      );
      // Back to whatever sent us here — typically the game that was blocked.
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.dashboard);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Verification failed',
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
              'Verify your phone number',
              variant: TextVariant.headingH2,
              weight: TextWeight.bold,
            ),
            const SizedBox(height: AppSpacing.s1_5),
            const AppText(
              "We'll text you a code to confirm this number belongs to you.",
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
            ),
            const SizedBox(height: AppSpacing.s8),

            AppTextField(
              label: 'Phone Number',
              controller: _phone,
              hintText: 'Enter phone number…',
              required: true,
              keyboardType: TextInputType.phone,
              leadingIcon: Icons.phone_outlined,
              validator: Validators.phoneNumber,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _sendCode(),
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
            if (_codeSent) ...[
              const SizedBox(height: AppSpacing.s5),
              Form(
                key: _otpFormKey,
                child: AppTextField(
                  label: 'Verification code',
                  controller: _otp,
                  hintText: 'Enter the 6-digit code…',
                  required: true,
                  keyboardType: TextInputType.number,
                  leadingIcon: Icons.sms_outlined,
                  validator: Validators.otp,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _confirmCode(),
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: 'Send a new code',
                  variant: AppButtonVariant.link,
                  size: AppButtonSize.xs,
                  onPressed: _submitting ? null : _sendCode,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s6),

            // Consent & Terms panel
            Container(
              padding: const EdgeInsets.all(AppSpacing.s4),
              decoration: BoxDecoration(
                color: AppColors.backgroundCanvas,
                borderRadius: AppRadius.brLg,
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'Consent & Terms',
                    variant: TextVariant.bodySm,
                    weight: TextWeight.semibold,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  const AppText(
                    'By continuing you agree to receive account and security '
                    'messages at this number. Message and data rates may apply.',
                    variant: TextVariant.bodySm,
                    color: TextColorToken.secondary,
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: Checkbox(
                          value: _agreed,
                          onChanged: (v) =>
                              setState(() => _agreed = v ?? false),
                          side: const BorderSide(
                            color: AppColors.borderStrong,
                          ),
                          activeColor: AppColors.actionPrimaryDefault,
                          checkColor: AppColors.textOnBrand,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: AppText(
                            'I agree to the Terms and Conditions.',
                            variant: TextVariant.bodySm,
                            color: TextColorToken.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s8),

            AppButton(
              label: _codeSent
                  ? (_submitting ? 'Verifying…' : 'Verify Code')
                  : (_submitting ? 'Sending…' : 'Send Code'),
              fullWidth: true,
              loading: _submitting,
              onPressed: _submitting
                  ? null
                  : (_codeSent ? _confirmCode : _sendCode),
            ),
          ],
        ),
      ),
    );
  }
}
