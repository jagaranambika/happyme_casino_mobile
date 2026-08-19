// Port of components/modal/BuyCoins/PlayForFree.tsx — four gradient cards
// pointing at the no-purchase routes to coins.
//
// Static content in the web app too; the gradients and copy are transcribed.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/external_links.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';

class _FreeCard {
  const _FreeCard({
    required this.title,
    required this.gradient,
    required this.icon,
    this.route,
    this.link,
  });

  final String title;
  final List<Color> gradient;
  final String icon;

  /// In-app destination, when there is one.
  final String? route;

  /// External destination, when the route is off-platform.
  final Uri? link;
}

/// The four cards, in the web's order — gradients lifted from its Tailwind
/// `from-…/via-…/to-…` triples.
final _cards = <_FreeCard>[
  const _FreeCard(
    title: "Free GC top up when you're running low.",
    gradient: [Color(0xFF5A2D0C), Color(0xFF8B5A2B), Color(0xFFC08A3C)],
    icon: 'assets/images/coins/coin-stack.png',
    route: AppRoutes.requestPostalCode,
  ),
  _FreeCard(
    title: 'Enter a SC no-cost giveaway contest via Facebook',
    gradient: const [Color(0xFF0F3C8A), Color(0xFF1E5BB8), Color(0xFF6FB1FF)],
    icon: 'assets/images/coins/facebook.png',
    link: ExternalLinks.facebook,
  ),
  const _FreeCard(
    title: 'Get rewards with the Daily Bonus',
    gradient: [Color(0xFF0F3F3F), Color(0xFF1F7A7A), Color(0xFF4FD1C5)],
    icon: 'assets/images/coins/coin-box-get-coin.png',
  ),
  _FreeCard(
    title: 'Enter a SC no-cost giveaway contest via Facebook',
    gradient: const [Color(0xFF6B21A8), Color(0xFFA855F7), Color(0xFFEC4899)],
    icon: 'assets/images/coins/message-icon.png',
    link: ExternalLinks.instagram,
  ),
];

class PlayForFreeTab extends StatelessWidget {
  const PlayForFreeTab({super.key, this.onOpenDailyBonus});

  /// The third card points back at the Daily Bonus tab rather than a route.
  final VoidCallback? onOpenDailyBonus;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s8,
      ),
      children: [
        const AppText(
          'No purchase is ever necessary. These are the free routes to coins.',
          variant: TextVariant.bodySm,
          color: TextColorToken.secondary,
        ),
        const SizedBox(height: AppSpacing.s4),
        for (final card in _cards) ...[
          _Card(card: card, onOpenDailyBonus: onOpenDailyBonus),
          const SizedBox(height: AppSpacing.s3),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.card, this.onOpenDailyBonus});

  final _FreeCard card;
  final VoidCallback? onOpenDailyBonus;

  Future<void> _follow(BuildContext context) async {
    if (card.route != null) {
      context.go(card.route!);
      return;
    }
    if (card.link != null) {
      final opened = await ExternalLinks.open(card.link!);
      if (!opened && context.mounted) {
        AppToast.show(
          context,
          title: 'Could not open that link',
          description: 'No app on this device could handle it.',
          variant: ToastVariant.error,
        );
      }
      return;
    }
    onOpenDailyBonus?.call();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brXl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: card.gradient,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      card.title,
                      variant: TextVariant.bodyMd,
                      weight: TextWeight.semibold,
                      color: TextColorToken.white,
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    // Web uses a secondary button; on the gradient a light
                    // outline keeps contrast without a second surface colour.
                    _LearnMore(onTap: () => _follow(context)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Image.asset(
                card.icon,
                width: 64,
                height: 64,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox(width: 64),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LearnMore extends StatelessWidget {
  const _LearnMore({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(
        side: BorderSide(color: Colors.white54),
      ),
      child: InkWell(
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s2,
          ),
          child: AppText(
            'Learn More',
            variant: TextVariant.labelSm,
            weight: TextWeight.bold,
            color: TextColorToken.white,
          ),
        ),
      ),
    );
  }
}
