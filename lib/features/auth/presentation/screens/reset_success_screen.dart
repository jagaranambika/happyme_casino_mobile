// Port of src/pages/components/ResetPasswordSuccess.tsx.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/auth_layout.dart';

class ResetSuccessScreen extends StatelessWidget {
  const ResetSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) => AuthLayout(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                height: 64,
                width: 64,
                decoration: const BoxDecoration(
                  color: AppColors.feedbackSuccessBgSubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.feedbackSuccessIcon,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            const AppText(
              'Password updated',
              variant: TextVariant.headingH2,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            const AppText(
              'Your password has been changed. Sign in with your new password '
              'to keep playing.',
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s8),
            AppButton(
              label: 'Back to Login',
              fullWidth: true,
              onPressed: () => context.go(AppRoutes.login),
            ),
          ],
        ),
      );
}
