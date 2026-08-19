// The mobile overlay every promo popup shares.
//
// Web renders these as centred dialogs, which do not translate: the content is
// tall, phones are narrow, and a dialog that fills the screen is just a worse
// sheet. So this is a draggable bottom sheet — thumb-reachable, dismissible by
// swipe or scrim tap, and it grows with its content rather than clipping.
//
// A grabber, a hero band, then scrolling content with the CTA pinned at the
// bottom so it never scrolls out of reach.

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';

/// Opens a promo sheet and completes when it closes.
///
/// `barrierDismissible` is on by default — matching the web's scrim click —
/// but the chained popups pass false so a stray tap cannot skip a step.
Future<void> showPromoSheet(
  BuildContext context, {
  required Widget child,
  bool dismissible = true,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.66),
    builder: (_) => child,
  );
}

class PromoSheet extends StatelessWidget {
  const PromoSheet({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.heroAsset,
    this.heroIcon,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.footnote,
    this.busy = false,
    this.initialSize = 0.72,
  });

  final String title;
  final String? subtitle;

  /// The scrolling middle. Kept a plain widget so each promo lays out its own
  /// reward figures, mission list, referral codes and so on.
  final Widget body;

  final String? heroAsset;
  final IconData? heroIcon;

  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// Small print — the sweepstakes disclaimers these promos carry.
  final String? footnote;

  final bool busy;
  final double initialSize;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: initialSize,
      minChildSize: 0.4,
      maxChildSize: 0.94,
      builder: (context, scrollController) => DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.backgroundSurface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.x4l),
          ),
          border: Border(
            top: BorderSide(color: AppColors.borderBrandAlpha16),
          ),
        ),
        child: Column(
          children: [
            const _Grabber(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s5,
                  0,
                  AppSpacing.s5,
                  AppSpacing.s4,
                ),
                children: [
                  _Hero(asset: heroAsset, icon: heroIcon),
                  const SizedBox(height: AppSpacing.s4),
                  AppText(
                    title,
                    variant: TextVariant.headingH3,
                    weight: TextWeight.bold,
                    align: TextAlign.center,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.s2),
                    AppText(
                      subtitle!,
                      variant: TextVariant.bodySm,
                      color: TextColorToken.secondary,
                      align: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s5),
                  body,
                  if (footnote != null) ...[
                    const SizedBox(height: AppSpacing.s5),
                    AppText(
                      footnote!,
                      variant: TextVariant.bodyXs,
                      color: TextColorToken.tertiary,
                      align: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            // Actions stay pinned so a long body never buries the CTA.
            if (primaryLabel != null || secondaryLabel != null)
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s5,
                  AppSpacing.s3,
                  AppSpacing.s5,
                  AppSpacing.s5,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.borderSubtle),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      if (secondaryLabel != null) ...[
                        Expanded(
                          child: AppButton(
                            label: secondaryLabel!,
                            variant: AppButtonVariant.secondary,
                            fullWidth: true,
                            onPressed: busy ? null : onSecondary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s3),
                      ],
                      if (primaryLabel != null)
                        Expanded(
                          flex: secondaryLabel == null ? 1 : 1,
                          child: AppButton(
                            label: primaryLabel!,
                            fullWidth: true,
                            loading: busy,
                            onPressed: busy ? null : onPrimary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
      child: Container(
        width: 40,
        height: 4,
        decoration: const BoxDecoration(
          color: AppColors.borderDefault,
          borderRadius: AppRadius.brFull,
        ),
      ),
    );
  }
}

/// Teal-glow band behind the promo art, echoing the web dialogs' gradient.
class _Hero extends StatelessWidget {
  const _Hero({this.asset, this.icon});

  final String? asset;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brXxl,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.textBrand.withValues(alpha: 0.12),
              AppColors.backgroundSurface,
            ],
          ),
        ),
        alignment: Alignment.center,
        child: asset != null
            ? Image.asset(
                asset!,
                height: 120,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  icon ?? Icons.card_giftcard,
                  size: 56,
                  color: AppColors.textBrand,
                ),
              )
            : Icon(
                icon ?? Icons.card_giftcard,
                size: 56,
                color: AppColors.textBrand,
              ),
      ),
    );
  }
}

/// Reward figure used across the promos — a coin, an amount, a caption.
class PromoReward extends StatelessWidget {
  const PromoReward({
    super.key,
    required this.amount,
    required this.caption,
    required this.gold,
  });

  final String amount;
  final String caption;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final color = gold ? AppColors.brandHappyGold : AppColors.textBrand;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurfaceRaised,
        borderRadius: AppRadius.brXl,
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.monetization_on, size: 20, color: color),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: AppText(
                  amount,
                  variant: TextVariant.headingH5,
                  weight: TextWeight.bold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          AppText(
            caption,
            variant: TextVariant.labelXs,
            color: TextColorToken.tertiary,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
