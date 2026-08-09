// Port of src/pages/components/ForgetPassword.tsx.
//
// Posts to /reset-password, which only *requests* the reset email; the new
// password is committed later from the emailed link (see ResetPasswordScreen).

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

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final email = _email.text.trim();

    try {
      await ref.read(authRepositoryProvider).requestPasswordReset(email);
      if (!mounted) return;
      ref.read(sessionStoreProvider).pendingAccount = email;
      context.go('${AppRoutes.emailSent}?type=forgot-password');
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Request failed',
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
              'Forgot your password?',
              variant: TextVariant.headingH2,
              weight: TextWeight.bold,
            ),
            const SizedBox(height: AppSpacing.s1_5),
            const AppText(
              "Enter your email and we'll send you a reset link.",
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
            ),
            const SizedBox(height: AppSpacing.s8),

            AppTextField(
              label: 'Email',
              controller: _email,
              hintText: 'Your email address',
              required: true,
              keyboardType: TextInputType.emailAddress,
              leadingIcon: Icons.mail_outline,
              validator: Validators.email,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: AppSpacing.s8),

            AppButton(
              label: _submitting ? 'Sending…' : 'Send Reset Link',
              fullWidth: true,
              loading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
            const SizedBox(height: AppSpacing.s4),
            Center(
              child: AppButton(
                label: 'Back to Login',
                variant: AppButtonVariant.link,
                size: AppButtonSize.sm,
                onPressed: () => context.go(AppRoutes.login),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
