// The lobby blocks that are not plain game rails: the missions banner, the
// ranked "Best of HappyMe" strip, the Jackpot category band, Quick Buy, and the
// site footer. Each is a port of the same-named component in Lobby.tsx /
// Page.tsx.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/external_links.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../data/coin_package.dart';
import '../../data/lobby_models.dart';
import '../providers/lobby_providers.dart';
import 'game_rail.dart';

/// Full-bleed art with a left-to-right scrim and copy over it. Shared by the
/// missions banner and the category band.
class BannerCard extends StatelessWidget {
  const BannerCard({
    super.key,
    required this.image,
    required this.minHeight,
    required this.child,
    this.alignment = Alignment.centerRight,
  });

  final String image;

  /// Floor, not a fixed size — the copy wraps differently across widths and
  /// locales, and a hard height clips it.
  final double minHeight;

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: ClipRRect(
        borderRadius: AppRadius.brXxl,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                image,
                fit: BoxFit.cover,
                alignment: alignment,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: AppColors.backgroundSurfaceRaised),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0, 0.45, 0.85],
                    colors: [
                      AppColors.backgroundSurface.withValues(alpha: 0.94),
                      AppColors.backgroundSurface.withValues(alpha: 0.6),
                      AppColors.backgroundSurface.withValues(alpha: 0.05),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Complete Daily Missions and Earn Rewards".
class MissionsBanner extends StatelessWidget {
  const MissionsBanner({super.key, required this.onCollect});

  final VoidCallback onCollect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: BannerCard(
        image: 'assets/images/lobby/daily-mission.png',
        minHeight: 190,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Web caps the copy at 60% so the art on the right stays visible.
            const FractionallySizedBox(
              widthFactor: 0.62,
              alignment: Alignment.centerLeft,
              child: AppText(
                'Complete Daily Missions and Earn Rewards',
                variant: TextVariant.headingH4,
                weight: TextWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            AppButton(
              label: "Collect Today's Rewards",
              size: AppButtonSize.sm,
              variant: AppButtonVariant.accent,
              onPressed: onCollect,
            ),
          ],
        ),
      ),
    );
  }
}

/// Ranked top-five strip. Each card sits beside a large outlined numeral, as
/// the web draws with `-webkit-text-stroke`.
class BestOfSection extends StatelessWidget {
  const BestOfSection({
    super.key,
    required this.games,
    required this.onPlay,
    required this.onSeeAll,
    this.loading = false,
  });

  final List<LobbyGame> games;
  final ValueChanged<LobbyGame> onPlay;
  final VoidCallback onSeeAll;
  final bool loading;

  static const double _cardWidth = 132;
  static const double _cardHeight = _cardWidth * 299 / 239;

  @override
  Widget build(BuildContext context) {
    if (!loading && games.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RailHeader(
            icon: '🌟',
            title: 'Best of HappyMe',
            onViewAll: onSeeAll,
          ),
          SizedBox(
            height: _cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: games.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s3),
              itemBuilder: (_, i) => Row(
                children: [
                  _RankNumeral(rank: i + 1),
                  const SizedBox(width: AppSpacing.s1),
                  SizedBox(
                    width: _cardWidth,
                    child: GameCard(
                      game: games[i],
                      badge: 'HOT',
                      onTap: () => onPlay(games[i]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankNumeral extends StatelessWidget {
  const _RankNumeral({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$rank',
      style: TextStyle(
        fontSize: 84,
        height: 1,
        fontWeight: FontWeight.w800,
        // Outline only — the fill stays transparent, same as the web stroke.
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.borderDefault,
      ),
    );
  }
}

/// Teal category tile with its own rail — "Jackpot Games".
class CategoryBand extends StatelessWidget {
  const CategoryBand({
    super.key,
    required this.title,
    required this.image,
    required this.games,
    required this.onPlay,
    this.loading = false,
  });

  final String title;
  final String image;
  final List<LobbyGame> games;
  final ValueChanged<LobbyGame> onPlay;
  final bool loading;

  static const double _cardWidth = 116;
  static const double _cardHeight = _cardWidth * 299 / 239;

  @override
  Widget build(BuildContext context) {
    if (!loading && games.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: ClipRRect(
        borderRadius: AppRadius.brXxl,
        child: Container(
          // #012d31 in the web — the same deep teal surface for every band.
          color: const Color(0xFF012D31),
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    image,
                    height: 40,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.emoji_events,
                      color: AppColors.textAccent,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: AppText(
                      title,
                      variant: TextVariant.headingH5,
                      weight: TextWeight.bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              SizedBox(
                height: _cardHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: games.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.s3),
                  itemBuilder: (_, i) => SizedBox(
                    width: _cardWidth,
                    child: GameCard(
                      game: games[i],
                      onTap: () => onPlay(games[i]),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quick Buy coin packages.
class QuickBuySection extends ConsumerWidget {
  const QuickBuySection({super.key, required this.onBuy});

  final ValueChanged<CoinPackage> onBuy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packages = ref.watch(quickBuyProvider).valueOrNull ?? const [];
    if (packages.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RailHeader(icon: '🛒', title: 'Quick Buy'),
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: packages.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s3),
              itemBuilder: (_, i) => _QuickBuyCard(
                item: packages[i],
                onBuy: () => onBuy(packages[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickBuyCard extends StatelessWidget {
  const _QuickBuyCard({required this.item, required this.onBuy});

  final CoinPackage item;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final original = item.originalPriceFormatted;

    return Container(
      width: 168,
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXl,
        border: Border.all(
          color: item.isFeatured
              ? AppColors.textBrand
              : AppColors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.badgeLabel != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s2,
                vertical: 2,
              ),
              decoration: const BoxDecoration(
                color: AppColors.backgroundAccentAlpha16,
                borderRadius: AppRadius.brFull,
              ),
              child: AppText(
                item.badgeLabel!,
                variant: TextVariant.labelXs,
                weight: TextWeight.bold,
                color: TextColorToken.accent,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const Spacer(),
          Row(
            children: [
              const Icon(Icons.monetization_on,
                  size: 16, color: AppColors.brandHappyGold),
              const SizedBox(width: AppSpacing.s1),
              Expanded(
                child: AppText(
                  'GC ${item.goldFormatted}',
                  variant: TextVariant.labelMd,
                  weight: TextWeight.bold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          AppText(
            '+ SC ${item.freeSc} free',
            variant: TextVariant.bodyXs,
            color: TextColorToken.brand,
          ),
          const SizedBox(height: AppSpacing.s3),
          // Price + struck-through original. Both shrink rather than overflow:
          // four-figure packages push this past the card width otherwise.
          Row(
            children: [
              Flexible(
                child: AppText(
                  item.priceFormatted,
                  variant: TextVariant.labelMd,
                  weight: TextWeight.bold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (original != null) ...[
                const SizedBox(width: AppSpacing.s2),
                Flexible(
                  child: Text(
                    original,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.styleFor(
                      TextVariant.bodyXs,
                      color: TextColorToken.tertiary,
                    ).copyWith(decoration: TextDecoration.lineThrough),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          AppButton(
            label: 'Buy',
            size: AppButtonSize.xs,
            fullWidth: true,
            onPressed: onBuy,
          ),
        ],
      ),
    );
  }
}

/// One footer link. `href` leaves the app, `route` navigates in-app, and
/// neither means the web has no destination for it yet either.
class FooterLink {
  const FooterLink(this.label, {this.href, this.route});

  final String label;
  final Uri? href;
  final String? route;

  bool get isInert => href == null && route == null;
}

/// Port of SiteFooter in Page.tsx, including FOOTER_COLUMNS.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key, this.onInertTap});

  /// Called for links the web app leaves without a destination.
  final ValueChanged<String>? onInertTap;

  static List<(String, List<FooterLink>)> get _columns => [
        (
          'LEGAL',
          [
            FooterLink('Terms and Conditions',
                href: ExternalLinks.termsAndConditions),
            const FooterLink('Your Privacy Choices'),
            FooterLink('Privacy Policy', href: ExternalLinks.privacyPolicy),
            FooterLink('Sweeps Rules', href: ExternalLinks.sweepsRules),
            const FooterLink('State Eligibility'),
          ],
        ),
        (
          'SUPPORT',
          [
            const FooterLink('Support Center', route: AppRoutes.support),
            const FooterLink('FAQ', route: AppRoutes.support),
            FooterLink('Responsible Gaming',
                href: ExternalLinks.responsibleGameplay),
          ],
        ),
        (
          'SOCIALS',
          [
            FooterLink('Facebook', href: ExternalLinks.facebook),
            FooterLink('Instagram', href: ExternalLinks.instagram),
            FooterLink('Discord', href: ExternalLinks.discord),
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: const BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => context.go(AppRoutes.dashboard),
            child: Image.asset(
              'assets/images/logo.png',
              height: 34,
              errorBuilder: (_, __, ___) => const AppText(
                'HappyMe',
                variant: TextVariant.headingH5,
                weight: TextWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          const AppText(
            'It is always free to enter or win promotions and prizes. NO '
            'PURCHASE IS NECESSARY. Void where prohibited by Law. Terms & '
            'Conditions apply. 18+.',
            variant: TextVariant.bodyXs,
            color: TextColorToken.tertiary,
          ),
          const SizedBox(height: AppSpacing.s6),
          for (final (heading, links) in _columns) ...[
            AppText(
              heading,
              variant: TextVariant.labelSm,
              weight: TextWeight.bold,
              color: TextColorToken.brand,
            ),
            const SizedBox(height: AppSpacing.s2),
            for (final link in links)
              InkWell(
                onTap: () => _follow(context, link),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
                  child: Row(
                    children: [
                      AppText(
                        link.label,
                        variant: TextVariant.bodySm,
                        color: TextColorToken.secondary,
                      ),
                      if (link.href != null) ...[
                        const SizedBox(width: AppSpacing.s1),
                        const Icon(
                          Icons.open_in_new,
                          size: 12,
                          color: AppColors.textTertiary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.s5),
          ],
        ],
      ),
    );
  }
}

/// Web uses <a href> for PDFs/socials and a router push for support links; the
/// same split, with an honest message for the entries the web leaves dead.
Future<void> _follow(BuildContext context, FooterLink link) async {
  if (link.route != null) {
    context.go(link.route!);
    return;
  }
  if (link.href != null) {
    final opened = await ExternalLinks.open(link.href!);
    if (!opened && context.mounted) {
      AppToast.show(
        context,
        title: 'Could not open ${link.label}',
        description: 'No app on this device could handle that link.',
        variant: ToastVariant.error,
      );
    }
    return;
  }
  // No href in FOOTER_COLUMNS either — say so rather than doing nothing.
  AppToast.show(
    context,
    title: '${link.label} is not available yet',
    description: 'The web app has no destination for this link either.',
  );
}
