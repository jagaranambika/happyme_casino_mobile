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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final account = ref.read(sessionStoreProvider).pendingAccount;
      if (account == null || account.isEmpty) {
        if (mounted) context.go(AppRoutes.login);
      }
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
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

    final account = ref.read(sessionStoreProvider).pendingAccount;
    if (account == null) return;

    setState(() => _submitting = true);

    try {
      final sent = await ref.read(authRepositoryProvider).verifyPhoneNumber(
            account: account,
            phoneNumber: _phone.text.trim(),
          );
      if (!mounted) return;
      AppToast.show(
        context,
        title: sent ? 'Code sent' : 'Continuing to verification',
        description: sent
            ? 'We sent a verification code to your phone.'
            : 'Phone verification is not enabled yet — use the code from your '
                'email to continue.',
        variant: sent ? ToastVariant.success : ToastVariant.warning,
      );
      context.go(AppRoutes.verifyOtp);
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
              onFieldSubmitted: (_) => _submit(),
              autofillHints: const [AutofillHints.telephoneNumber],
            ),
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
              label: _submitting ? 'Sending…' : 'Send Code',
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
