// Google / Facebook pill buttons plus the "OR CONTINUE WITH" divider, as they
// appear above the form on the web Login and Signup cards.
//
// The OAuth flows themselves are not wired on mobile — that needs
// google_sign_in / flutter_facebook_auth plus per-platform client IDs and
// redirect URIs. Tapping either button says so rather than failing silently.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_text.dart';
import 'app_toast.dart';

class SocialAuthRow extends StatelessWidget {
  const SocialAuthRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Row(
          children: [
            Expanded(
              child: _SocialButton(
                asset: 'assets/images/social/google.png',
                label: 'Google',
                background: Colors.white,
                foreground: Color(0xFF1F1F1F),
              ),
            ),
            SizedBox(width: AppSpacing.s2),
            Expanded(
              child: _SocialButton(
                asset: 'assets/images/social/facebook.png',
                label: 'Facebook',
                // Facebook brand blue, matching FacebookLoginButton's pill.
                background: Color(0xFF1877F2),
                foreground: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.borderDefault)),
            const SizedBox(width: AppSpacing.s2),
            Text(
              'OR CONTINUE WITH',
              style: AppText.styleFor(
                TextVariant.labelSm,
                weight: TextWeight.semibold,
                color: TextColorToken.tertiary,
              ).copyWith(letterSpacing: 1.5),
            ),
            const SizedBox(width: AppSpacing.s2),
            const Expanded(child: Divider(color: AppColors.borderDefault)),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.asset,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String asset;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: AppRadius.brFull,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => AppToast.show(
          context,
          title: '$label sign-in is not available yet',
          description: 'Use your email and password for now.',
          variant: ToastVariant.info,
        ),
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                asset,
                width: 20,
                height: 20,
                errorBuilder: (_, __, ___) =>
                    Icon(Icons.login, size: 20, color: foreground),
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                label,
                style: AppText.styleFor(
                  TextVariant.labelMd,
                  weight: TextWeight.semibold,
                ).copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
