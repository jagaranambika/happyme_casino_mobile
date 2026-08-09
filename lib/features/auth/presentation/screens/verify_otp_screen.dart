// Port of src/pages/components/VerifyOTP.tsx.
//
// Reached two ways: after signup, and after a login from an untrusted device
// (the /login response comes back with requiresOtp instead of a token).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../shared/widgets/auth_layout.dart';
import '../providers/auth_providers.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  const VerifyOtpScreen({super.key});

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  bool _submitting = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    // No pending account means the player deep-linked here directly; the web
    // app redirects to /login in exactly this case.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final account = ref.read(sessionStoreProvider).pendingAccount;
      if (account == null || account.isEmpty) {
        if (mounted) context.go(AppRoutes.login);
      }
    });
  }

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final account = ref.read(sessionStoreProvider).pendingAccount;
    if (account == null) return;

    setState(() => _submitting = true);

    try {
      final result = await ref.read(authRepositoryProvider).verifyDeviceOtp(
            account: account,
            otp: _otp.text.trim(),
          );

      await ref.read(authControllerProvider.notifier).signIn(result.token);
      if (!mounted) return;
      ref.read(sessionStoreProvider).clear();
      context.go(AppRoutes.dashboard);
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

  Future<void> _resend() async {
    final account = ref.read(sessionStoreProvider).pendingAccount;
    if (account == null) return;

    setState(() => _resending = true);
    try {
      final sent =
          await ref.read(authRepositoryProvider).resendVerification(account);
      if (!mounted) return;
      AppToast.show(
        context,
        title: sent ? 'Code sent' : 'Resend unavailable',
        description: sent
            ? 'We sent a new code to $account.'
            : 'Resending is not enabled yet. Check the email already sent to '
                '$account, or sign in again to get a new code.',
        variant: sent ? ToastVariant.success : ToastVariant.warning,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Could not resend',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.read(sessionStoreProvider).pendingAccount ?? '';

    return AuthLayout(
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppText(
            'Wrong account?',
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
              'Verify it’s you',
              variant: TextVariant.headingH2,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s1_5),
            AppText(
              account.isEmpty
                  ? 'Enter the 6-digit code we sent you.'
                  : 'Enter the 6-digit code we sent to $account.',
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s8),

            AppTextField(
              label: 'Verification code',
              controller: _otp,
              hintText: '123456',
              required: true,
              maxLength: 6,
              keyboardType: TextInputType.number,
              leadingIcon: Icons.password_outlined,
              validator: Validators.otp,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              autofillHints: const [AutofillHints.oneTimeCode],
            ),
            const SizedBox(height: AppSpacing.s8),

            AppButton(
              label: _submitting ? 'Verifying…' : 'Verify',
              fullWidth: true,
              loading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
            const SizedBox(height: AppSpacing.s4),
            Center(
              child: AppButton(
                label: _resending ? 'Sending…' : "Didn't get a code? Resend",
                variant: AppButtonVariant.link,
                size: AppButtonSize.sm,
                onPressed: _resending ? null : _resend,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
