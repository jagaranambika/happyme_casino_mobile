// Port of src/pages/components/Login.tsx.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_banner.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../shared/widgets/auth_layout.dart';
import '../../../../shared/widgets/social_auth_row.dart';
import '../providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _account = TextEditingController();
  final _password = TextEditingController();

  bool _submitting = false;

  /// Suspended / restricted / self-excluded accounts get an inline banner here
  /// rather than a toast, matching web.
  String? _restrictionTitle;
  String? _restrictionMessage;

  @override
  void initState() {
    super.initState();
    // A mid-session 403 bounces the player here with a message to show.
    final stashed = ref.read(authControllerProvider).restrictionMessage;
    if (stashed != null) {
      _restrictionTitle = 'Take a Break';
      _restrictionMessage = stashed;
    }
  }

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _restrictionMessage = null;
    });

    final account = _account.text.trim();

    try {
      final result = await ref.read(authRepositoryProvider).login(
            account: account,
            password: _password.text,
          );

      if (!mounted) return;

      if (result.requiresOtp) {
        // Carry the account to the OTP screen, like sessionStorage does on web.
        ref.read(sessionStoreProvider).pendingAccount = account;
        context.go(AppRoutes.verifyOtp);
        return;
      }

      await ref.read(authControllerProvider.notifier).signIn(result.token!);
      if (!mounted) return;
      context.go(AppRoutes.dashboard);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isRestriction) {
        setState(() {
          _restrictionTitle = 'Take a Break';
          _restrictionMessage = e.message;
        });
      } else {
        AppToast.show(
          context,
          title: 'Login failed',
          description: e.message,
          variant: ToastVariant.error,
        );
      }
    } catch (_) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Login failed',
        description: 'An error occurred during login',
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
            'New to HappyMe?',
            variant: TextVariant.bodyMd,
            weight: TextWeight.semibold,
          ),
          const SizedBox(width: AppSpacing.s2),
          AppButton(
            label: 'Create an Account',
            variant: AppButtonVariant.link,
            size: AppButtonSize.sm,
            onPressed: () => context.go(AppRoutes.register),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppText(
              'Welcome back',
              variant: TextVariant.headingH1,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s1),
            const AppText(
              'Sign in to keep your winning streak alive.',
              variant: TextVariant.bodyMd,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s8),

            const SocialAuthRow(),
            const SizedBox(height: AppSpacing.s8),

            if (_restrictionMessage != null) ...[
              AppBanner(
                title: _restrictionTitle ?? 'Take a Break',
                message: _restrictionMessage!,
                action: AppButton(
                  label: 'Contact Support',
                  variant: AppButtonVariant.link,
                  size: AppButtonSize.xs,
                  onPressed: () => AppToast.show(
                    context,
                    title: 'Support',
                    description:
                        'Support requests are not available in the app yet.',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
            ],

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
              hintText: 'Your password',
              required: true,
              obscure: true,
              leadingIcon: Icons.lock_outline,
              validator: Validators.loginPassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              autofillHints: const [AutofillHints.password],
            ),
            const SizedBox(height: AppSpacing.s4),

            Center(
              child: AppButton(
                label: 'Forgot Password?',
                variant: AppButtonVariant.link,
                size: AppButtonSize.sm,
                onPressed: () => context.push(AppRoutes.forgotPassword),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),

            AppButton(
              label: _submitting ? 'Signing in…' : 'Sign In',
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
