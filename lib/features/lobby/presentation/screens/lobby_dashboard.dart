// Port of src/pages/Lobby.tsx — the signed-in lobby.
//
// Dashboard.tsx renders this instead of the marketing page once a player is
// authenticated, so the two live side by side rather than one replacing the
// other. Rails come from GET /lobby/dashboard.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/lobby_models.dart';
import '../providers/lobby_providers.dart';
import '../widgets/game_rail.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/lobby_header.dart';
import '../widgets/side_panel.dart';
import '../../../promos/presentation/promo_chain.dart';
import '../../../promos/presentation/widgets/promotions_rail.dart';
import '../widgets/lobby_sections.dart';

class LobbyDashboard extends ConsumerWidget {
  const LobbyDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(lobbySectionsProvider);
    final sections = async.valueOrNull ?? LobbySections.empty;
    final loading = async.isLoading;
    final signedIn = ref.watch(authControllerProvider).isAuthenticated;

    void play(LobbyGame game) {
      // Mirrors useLobbyGames.playGame: guests are sent to sign in first.
      if (!signedIn) {
        context.go(AppRoutes.login);
        return;
      }
      _comingSoon(context, game.name);
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      endDrawer: const SidePanel(),
      // Drives the automatic popup sequence once the profile gate is ready.
      body: PromoChain(
        child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const LobbyHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => ref.refresh(lobbySectionsProvider.future),
                color: AppColors.textBrand,
                backgroundColor: AppColors.backgroundSurface,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    AppSpacing.s2,
                    AppSpacing.s4,
                    AppSpacing.s8,
                  ),
                  children: [
                    HeroCarousel(
                      claimLabel: 'Claim Welcome Offer',
                      onClaim: () => context.go(AppRoutes.buyCoins),
                    ),
                    const SizedBox(height: AppSpacing.s6),
                    const _CategoryNav(),
                    const SizedBox(height: AppSpacing.s6),
                    const PromotionsRail(),
                    const SizedBox(height: AppSpacing.s8),

                    if (async.hasError) ...[
                      const _RailsUnavailable(),
                      const SizedBox(height: AppSpacing.s8),
                    ],

                    // Order follows Lobby.tsx top to bottom.
                    if (sections.continuePlaying?.isNotEmpty ?? false)
                      GameRail(
                        icon: '▶️',
                        title: 'Continue Playing',
                        games: sections.continuePlaying!,
                        onPlay: play,
                        badges: const {0: 'HOT', 2: 'NEW'},
                      ),
                    GameRail(
                      icon: '🔥',
                      title: 'Hottest Game Right Now',
                      games: sections.hottestGames,
                      onPlay: play,
                      loading: loading,
                      badges: const {0: 'HOT'},
                    ),
                    GameRail(
                      icon: '🎮',
                      title: 'New Releases',
                      games: sections.newReleases,
                      onPlay: play,
                      loading: loading,
                      onViewAll: () => context.go(AppRoutes.games),
                    ),
                    GameRail(
                      icon: '🎁',
                      title: 'Buying Features',
                      games: sections.buyingFeatures,
                      onPlay: play,
                      loading: loading,
                      onViewAll: () => context.go(AppRoutes.games),
                    ),
                    GameRail(
                      icon: '⭐',
                      title: 'Top Games',
                      games: sections.topGames,
                      onPlay: play,
                      loading: loading,
                      badges: const {1: 'HOT'},
                      onViewAll: () => context.go(AppRoutes.games),
                    ),
                    MissionsBanner(
                      onCollect: () => context.go(AppRoutes.rewardExtra),
                    ),
                    BestOfSection(
                      games: sections.bestOfHappyMe,
                      onPlay: play,
                      loading: loading,
                      onSeeAll: () => context.go(AppRoutes.games),
                    ),
                    CategoryBand(
                      title: 'Jackpot Games',
                      image: 'assets/images/lobby/jackpot.png',
                      // Web reuses the featured mix here until jackpot tags
                      // exist on the backend.
                      games: sections.featuredGames,
                      onPlay: play,
                      loading: loading,
                    ),
                    GameRail(
                      icon: '🔥',
                      title: 'Revolver Games',
                      games: sections.revolverGames,
                      onPlay: play,
                      loading: loading,
                      badges: const {0: 'NEW'},
                      onViewAll: () => context.go(AppRoutes.games),
                    ),
                    GameRail(
                      icon: '🎮',
                      title: 'All Games',
                      games: sections.allGames,
                      onPlay: play,
                      loading: loading,
                      onViewAll: () => context.go(AppRoutes.games),
                    ),
                    QuickBuySection(
                      onBuy: (pkg) => context.go(AppRoutes.buyCoins),
                    ),
                    const SiteFooter(),
                  ],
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

/// The category band from Lobby.tsx's sub-nav. Seven across on desktop,
/// three per row here.
class _CategoryNav extends StatelessWidget {
  const _CategoryNav();

  /// CATEGORIES from Lobby.tsx — label and destination.
  static const _items = [
    ('🔍', 'Search Games', AppRoutes.games),
    ('✨', 'New Games', '${AppRoutes.games}?provider=new'),
    ('👑', 'Jackpot', '${AppRoutes.games}?provider=jackpot'),
    ('🎰', 'Classic Slots', '${AppRoutes.games}?provider=slot'),
    ('🎯', 'Revolver', '${AppRoutes.games}?provider=revolver'),
    ('🌆', 'Vegas Games', '${AppRoutes.games}?provider=vegas'),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.s3,
      crossAxisSpacing: AppSpacing.s3,
      childAspectRatio: 1.35,
      children: [
        for (final (icon, label, route) in _items)
          Material(
            color: AppColors.backgroundSurfaceRaised,
            borderRadius: AppRadius.brLg,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.go(route),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(icon, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: AppSpacing.s1),
                  AppText(
                    label,
                    variant: TextVariant.labelSm,
                    weight: TextWeight.semibold,
                    align: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Shown in place of the rails when /lobby/dashboard fails. Pull-to-refresh
/// retries.
class _RailsUnavailable extends StatelessWidget {
  const _RailsUnavailable();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXl,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: const Column(
        children: [
          Icon(Icons.cloud_off, color: AppColors.textTertiary, size: 28),
          SizedBox(height: AppSpacing.s2),
          AppText(
            'Games could not be loaded',
            variant: TextVariant.labelMd,
            weight: TextWeight.bold,
          ),
          SizedBox(height: AppSpacing.s1),
          AppText(
            'Pull down to try again.',
            variant: TextVariant.bodySm,
            color: TextColorToken.secondary,
          ),
        ],
      ),
    );
  }
}


void _comingSoon(BuildContext context, String what) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.backgroundSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              '$what is coming soon',
              variant: TextVariant.headingH5,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            const AppText(
              'Game launch and wallet flows are not wired to the backend yet.',
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}
