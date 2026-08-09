// Port of src/pages/components/EmailSent.tsx — the confirmation step shared by
// the signup and forgot-password flows (?type=registration|forgot-password).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../shared/widgets/auth_layout.dart';
import '../providers/auth_providers.dart';

class EmailSentScreen extends ConsumerStatefulWidget {
  const EmailSentScreen({super.key, required this.type});

  /// 'registration' or 'forgot-password'.
  final String type;

  @override
  ConsumerState<EmailSentScreen> createState() => _EmailSentScreenState();
}

class _EmailSentScreenState extends ConsumerState<EmailSentScreen> {
  bool _resending = false;

  bool get _isRegistration => widget.type == 'registration';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final account = ref.read(sessionStoreProvider).pendingAccount;
      if (account == null || account.isEmpty) {
        if (mounted) {
          context.go(_isRegistration ? AppRoutes.register : AppRoutes.login);
        }
      }
    });
  }

  Future<void> _resend() async {
    final account = ref.read(sessionStoreProvider).pendingAccount;
    if (account == null) return;

    setState(() => _resending = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      // requestPasswordReset has no "not deployed" case, so it counts as sent.
      final sent = _isRegistration
          ? await repo.resendVerification(account)
          : await repo.requestPasswordReset(account).then((_) => true);

      if (!mounted) return;
      AppToast.show(
        context,
        title: sent ? 'Email sent' : 'Resend unavailable',
        description: sent
            ? 'We sent another email to $account.'
            : 'Resending is not enabled yet. Check the email already sent to '
                '$account.',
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              height: 64,
              width: 64,
              decoration: const BoxDecoration(
                color: AppColors.backgroundBrandAlpha16,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mark_email_unread_outlined,
                color: AppColors.textBrand,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),

          AppText(
            _isRegistration ? 'Confirm your email' : 'Check your inbox',
            variant: TextVariant.headingH2,
            weight: TextWeight.bold,
            align: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s2),
          AppText(
            _isRegistration
                ? 'We sent a verification link to $account. Open it to activate '
                    'your account.'
                : 'We sent a password reset link to $account. Open it to choose '
                    'a new password.',
            variant: TextVariant.bodySm,
            color: TextColorToken.secondary,
            align: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),

          AppButton(
            label: 'Back to Login',
            fullWidth: true,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.go(AppRoutes.login),
          ),
          const SizedBox(height: AppSpacing.s4),
          Center(
            child: AppButton(
              label: _resending ? 'Sending…' : "Didn't get it? Resend email",
              variant: AppButtonVariant.link,
              size: AppButtonSize.sm,
              onPressed: _resending ? null : _resend,
            ),
          ),
        ],
      ),
    );
  }
}
