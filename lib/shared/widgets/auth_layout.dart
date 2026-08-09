// Port of src/pages/components/HappyMeLayout.tsx — the centred card shell every
// auth screen sits inside.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_text.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.child,
    this.footer,
    this.showLogo = true,
  });

  final Widget child;

  /// Renders in the raised strip at the bottom of the card (e.g. "New to
  /// HappyMe? Create an Account").
  final Widget? footer;

  final bool showLogo;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.backgroundCanvas,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s8,
              ),
              child: ConstrainedBox(
                // 560px card from the web design; on phones it just fills.
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showLogo) ...[
                      const _Wordmark(),
                      const SizedBox(height: AppSpacing.s8),
                    ],
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSurface,
                        borderRadius: AppRadius.brXxl,
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.s8),
                            child: child,
                          ),
                          if (footer != null)
                            Container(
                              width: double.infinity,
                              color: AppColors.backgroundSurfaceRaised,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s8,
                                vertical: AppSpacing.s6,
                              ),
                              child: footer,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    const AppText(
                      'Always free to play. No purchase necessary, ever.',
                      variant: TextVariant.bodySm,
                      color: TextColorToken.tertiary,
                      align: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    // Tapping the mark returns to the lobby, matching the web navbar's
    // `onNavigateHome`. The text fallback keeps the screen usable if the asset
    // ever goes missing.
    return Semantics(
      button: true,
      label: 'HappyMe Casino, go to lobby',
      child: GestureDetector(
        onTap: () => context.go(AppRoutes.dashboard),
        child: Image.asset(
          'assets/images/logo.png',
          height: 40,
          errorBuilder: (_, __, ___) => const AppText(
            'HappyMe',
            variant: TextVariant.headingH2,
            color: TextColorToken.brand,
            weight: TextWeight.bold,
          ),
        ),
      ),
    );
  }
}
