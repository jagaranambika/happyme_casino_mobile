// Shared scaffold for side-panel destinations whose web pages have not been
// ported yet (AccountDetails, GameplayLimits, Redeem, …).
//
// These exist so the panel navigates somewhere honest instead of dead-ending on
// a tap that does nothing. Each names the screen and what it will do, so the
// gap is visible in the app rather than only in the README.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.construction,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        title: AppText(
          title,
          variant: TextVariant.headingH5,
          weight: TextWeight.bold,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.dashboard),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.backgroundSurfaceRaised,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: AppColors.textBrand),
                ),
                const SizedBox(height: AppSpacing.s5),
                AppText(
                  title,
                  variant: TextVariant.headingH4,
                  weight: TextWeight.bold,
                  align: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s2),
                AppText(
                  description,
                  variant: TextVariant.bodySm,
                  color: TextColorToken.secondary,
                  align: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s6),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s4),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSurface,
                    borderRadius: AppRadius.brXl,
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: const AppText(
                    'This screen exists on the web app but has not been ported '
                    'to mobile yet. It is reachable so the menu works end to '
                    'end.',
                    variant: TextVariant.bodyXs,
                    color: TextColorToken.tertiary,
                    align: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.s6),
                AppButton(
                  label: 'Back to Lobby',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => context.go(AppRoutes.dashboard),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
