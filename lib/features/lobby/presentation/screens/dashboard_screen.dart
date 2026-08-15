// Port of src/pages/Dashboard.tsx.
//
// The route sits outside both auth guards, and the page itself forks: signed-in
// players get the full lobby (Lobby.tsx → LobbyDashboard) while logged-out
// visitors get this marketing landing page. Same split as Dashboard.tsx, which
// early-returns `<LobbyDashboard />` when authenticated.
//
// Sections below follow the numbered blocks in Dashboard.tsx. "Real Wins, Real
// Players" is skipped because the web wraps it in `{false && …}`.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/lobby_models.dart';
import '../providers/lobby_providers.dart';
import '../widgets/faq_accordion.dart';
import '../widgets/game_rail.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/lobby_header.dart';
import '../widgets/side_panel.dart';
import '../widgets/lobby_sections.dart';
import 'lobby_dashboard.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authControllerProvider).isAuthenticated;

    // Authenticated players get the game lobby; everyone else gets the pitch.
    if (signedIn) return const LobbyDashboard();

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      endDrawer: const SidePanel(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const LobbyHeader(),
            Expanded(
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
                    onClaim: () => context.go(AppRoutes.register),
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  const _FeaturedGames(),
                  const SizedBox(height: AppSpacing.s10),
                  const _DailyBonuses(),
                  const SizedBox(height: AppSpacing.s10),
                  const _WhyHappyMe(),
                  const SizedBox(height: AppSpacing.s10),
                  const _ReadyToWin(),
                  const SizedBox(height: AppSpacing.s10),
                  const _Faq(),
                  const SizedBox(height: AppSpacing.s10),
                  SiteFooter(
                    onLink: (label) => AppToast.show(
                      context,
                      title: '$label is not available yet',
                      description: 'This part of the app is still being built.',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 2. Featured games ─────────────────────────────────────────────────────────

/// Web renders twelve static tiles here. `/lobby/dashboard` is open to guests,
/// so this shows the real catalogue instead — same layout, live artwork.
class _FeaturedGames extends ConsumerWidget {
  const _FeaturedGames();

  static const _badges = {0: 'HOT', 1: 'HOT', 2: 'NEW', 7: 'HOT'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(lobbySectionsProvider);
    final games = (async.valueOrNull ?? LobbySections.empty).featuredGames;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RailHeader(
          icon: '🎮',
          title: 'Featured Games',
          viewAllLabel: 'Browse All Games',
          onViewAll: () => context.go(AppRoutes.register),
        ),
        if (async.isLoading)
          const SizedBox(
            height: 160,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.textBrand),
            ),
          )
        else if (games.isEmpty)
          const AppText(
            'Games are unavailable right now.',
            variant: TextVariant.bodySm,
            color: TextColorToken.secondary,
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: games.length > 6 ? 6 : games.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppSpacing.s3,
              crossAxisSpacing: AppSpacing.s3,
              childAspectRatio: 239 / 299,
            ),
            itemBuilder: (_, i) => GameCard(
              game: games[i],
              badge: _badges[i],
              // Any game tap from the marketing page means "sign up first".
              onTap: () => context.go(AppRoutes.register),
            ),
          ),
      ],
    );
  }
}

// ── 3. Daily bonuses ──────────────────────────────────────────────────────────

class _DailyBonuses extends StatelessWidget {
  const _DailyBonuses();

  static const _cards = [
    ('📅', 'Daily Login', 'Up to GC 5,000', 'Claim just by showing up'),
    ('🔥', '7-Day Streak', 'GC 25,000 + SC 0.5', 'Keep your streak alive'),
    (
      '🏆',
      'Monthly Challenge',
      'GC 100,000 + SC 2.0',
      'Complete missions to earn big',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // DailyBonusesBanner's own heading, not a generic section title.
        const AppText(
          'More generous\nevery single day',
          variant: TextVariant.headingH3,
          weight: TextWeight.bold,
        ),
        const SizedBox(height: AppSpacing.s5),
        for (final (emoji, label, value, desc) in _cards) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.s4),
            margin: const EdgeInsets.only(bottom: AppSpacing.s3),
            decoration: BoxDecoration(
              color: AppColors.backgroundSurface,
              borderRadius: AppRadius.brXl,
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.backgroundSurfaceSunken,
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(label,
                          variant: TextVariant.labelMd,
                          weight: TextWeight.bold),
                      const SizedBox(height: AppSpacing.s1),
                      AppText(
                        desc,
                        variant: TextVariant.bodyXs,
                        color: TextColorToken.secondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                AppText(
                  value,
                  variant: TextVariant.labelSm,
                  weight: TextWeight.bold,
                  color: TextColorToken.accent,
                  align: TextAlign.right,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ── 4. Why HappyMe ────────────────────────────────────────────────────────────

class _WhyHappyMe extends StatelessWidget {
  const _WhyHappyMe();

  static const _cards = [
    (
      'assets/images/why/coin-pouch.png',
      'Most Generous Bonuses',
      'Daily login rewards, weekly streaks, and monthly challenges that pay. '
          'We give away more.',
    ),
    (
      'assets/images/why/cash-out.png',
      'Fastest Cashout',
      'Redeem your Sweep Coins in 3 steps. No hidden fees, no 7-day wait. '
          'Most cashouts processed within hours.',
    ),
    (
      'assets/images/why/icon-gaming.png',
      'Premium Game Experience',
      "Hand-picked games from the world's top providers. Smooth gameplay, "
          'beautiful visuals, and fair mechanics.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppText(
          'WHY HAPPYME',
          variant: TextVariant.overline,
          color: TextColorToken.brand,
          weight: TextWeight.bold,
        ),
        const SizedBox(height: AppSpacing.s2),
        const AppText(
          'Built different on purpose',
          variant: TextVariant.headingH3,
          weight: TextWeight.bold,
          align: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.s6),
        for (final (asset, title, desc) in _cards) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.s5),
            margin: const EdgeInsets.only(bottom: AppSpacing.s4),
            decoration: const BoxDecoration(
              color: AppColors.backgroundSurfaceRaised,
              borderRadius: AppRadius.brXxl,
            ),
            child: Column(
              children: [
                Image.asset(
                  asset,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.star_outline,
                    size: 64,
                    color: AppColors.textAccent,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                AppText(
                  title,
                  variant: TextVariant.headingH5,
                  weight: TextWeight.bold,
                  align: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s2),
                AppText(
                  desc,
                  variant: TextVariant.bodySm,
                  color: TextColorToken.secondary,
                  align: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ── 6. Ready to win ───────────────────────────────────────────────────────────

class _ReadyToWin extends StatelessWidget {
  const _ReadyToWin();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brXxl,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundSurface,
          border: Border.all(color: AppColors.borderBrandAlpha16),
          borderRadius: AppRadius.brXxl,
        ),
        child: Stack(
          children: [
            // Mascot at its natural aspect, anchored bottom-right — never
            // stretched, and deliberately not a full-cover background. The
            // composed cta-section.png export is unusable here because it has
            // the headline baked into the artwork.
            //
            // Hidden on narrow screens, matching the web's `hidden sm:block`:
            // at phone width it sits directly behind the copy and hurts
            // legibility rather than adding anything.
            if (MediaQuery.sizeOf(context).width >= 640)
              Positioned(
                right: 0,
                bottom: 0,
                top: 0,
                child: Image.asset(
                  'assets/images/why/cta-mascot.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomRight,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            // Blends the mascot's left edge into the surface so the copy reads.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0, 0.42, 0.62, 0.9],
                    colors: [
                      AppColors.backgroundSurface,
                      AppColors.backgroundSurface,
                      AppColors.backgroundSurface.withValues(alpha: 0.85),
                      AppColors.backgroundSurface.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppText(
                    '✦  FREE TO PLAY  ·  NO PURCHASE NEEDED  ✦',
                    variant: TextVariant.labelSm,
                    weight: TextWeight.semibold,
                    color: TextColorToken.brand,
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  const AppText(
                    'Ready to Win?',
                    variant: TextVariant.headingH3,
                    weight: TextWeight.bold,
                  ),
                  const AppText(
                    'Create Your Free Account.',
                    variant: TextVariant.headingH3,
                    weight: TextWeight.bold,
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  // "Claim GC 200,000 + SC 2.0 on sign up." — the two amounts
                  // carry their own colours in the web markup.
                  RichText(
                    text: TextSpan(
                      style: AppText.styleFor(
                        TextVariant.bodySm,
                        color: TextColorToken.secondary,
                      ),
                      children: [
                        const TextSpan(text: 'Claim '),
                        TextSpan(
                          text: 'GC 200,000',
                          style: AppText.styleFor(
                            TextVariant.bodySm,
                            color: TextColorToken.accent,
                            weight: TextWeight.bold,
                          ),
                        ),
                        const TextSpan(text: ' + '),
                        TextSpan(
                          text: 'SC 2.0',
                          style: AppText.styleFor(
                            TextVariant.bodySm,
                            color: TextColorToken.brand,
                            weight: TextWeight.bold,
                          ),
                        ),
                        const TextSpan(text: ' on sign up.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  AppButton(
                    label: "Sign Up – It's Free!!",
                    onPressed: () => context.go(AppRoutes.register),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 7. FAQ ────────────────────────────────────────────────────────────────────

class _Faq extends StatelessWidget {
  const _Faq();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppText(
          'Frequently Asked Questions',
          variant: TextVariant.headingH4,
          weight: TextWeight.bold,
          align: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.s5),
        const FaqAccordion(),
        const SizedBox(height: AppSpacing.s10),
        const AppText(
          'Still got question?',
          variant: TextVariant.headingH5,
          weight: TextWeight.bold,
          align: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.s2),
        const AppText(
          'Visit our support center',
          variant: TextVariant.bodySm,
          color: TextColorToken.secondary,
          align: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.s4),
        AppButton(
          label: 'Help Center',
          onPressed: () => AppToast.show(
            context,
            title: 'The support centre is not available yet',
            description: 'It has not been built into the app.',
          ),
        ),
      ],
    );
  }
}
