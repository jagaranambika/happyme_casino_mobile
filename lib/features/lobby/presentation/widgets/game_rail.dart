// Horizontal game rail — the phone equivalent of the web Carousel + GameCard
// pair used by every section of Lobby.tsx.

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../data/lobby_models.dart';

/// Section header: emoji + title, with an optional "View All".
class RailHeader extends StatelessWidget {
  const RailHeader({
    super.key,
    required this.icon,
    required this.title,
    this.onViewAll,
    this.viewAllLabel = 'View All',
  });

  final String icon;
  final String title;
  final VoidCallback? onViewAll;

  /// Lobby rails say "View All"; the marketing page's Featured Games says
  /// "Browse All Games".
  final String viewAllLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: AppText(
              title,
              variant: TextVariant.headingH5,
              weight: TextWeight.bold,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onViewAll != null)
            AppButton(
              label: viewAllLabel,
              size: AppButtonSize.xs,
              variant: AppButtonVariant.secondary,
              onPressed: onViewAll,
            ),
        ],
      ),
    );
  }
}

class GameRail extends StatelessWidget {
  const GameRail({
    super.key,
    required this.icon,
    required this.title,
    required this.games,
    required this.onPlay,
    this.onViewAll,
    this.loading = false,
    this.badges = const {},
  });

  final String icon;
  final String title;
  final List<LobbyGame> games;
  final ValueChanged<LobbyGame> onPlay;
  final VoidCallback? onViewAll;
  final bool loading;

  /// Index → badge, as the web passes `badges={{ 0: "HOT", 2: "NEW" }}`.
  final Map<int, String> badges;

  static const double _cardWidth = 132;

  // Matches the web card ratio (239/299).
  static const double _cardHeight = _cardWidth * 299 / 239;

  @override
  Widget build(BuildContext context) {
    // An empty rail is dropped entirely rather than left as a bare heading.
    if (!loading && games.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RailHeader(icon: icon, title: title, onViewAll: onViewAll),
          SizedBox(
            height: _cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: loading ? 6 : games.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s3),
              itemBuilder: (_, i) => SizedBox(
                width: _cardWidth,
                child: loading
                    ? const _SkeletonCard()
                    : GameCard(
                        game: games[i],
                        badge: badges[i],
                        onTap: () => onPlay(games[i]),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.onTap,
    this.badge,
  });

  final LobbyGame game;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brXl,
      child: Material(
        color: AppColors.backgroundSurfaceRaised,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (game.hasImage)
                Image.network(
                  game.image,
                  fit: BoxFit.cover,
                  // Artwork is served from third-party CDNs; a slow or dead
                  // host must degrade to the title, never an exception.
                  loadingBuilder: (_, child, progress) =>
                      progress == null ? child : const _SkeletonCard(),
                  errorBuilder: (_, __, ___) => _CardFallback(name: game.name),
                )
              else
                _CardFallback(name: game.name),
              if (badge != null)
                Positioned(
                  top: AppSpacing.s2,
                  left: AppSpacing.s2,
                  child: _Badge(label: badge!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardFallback extends StatelessWidget {
  const _CardFallback({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.backgroundSurfaceRaised,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.casino_outlined,
                color: AppColors.textTertiary, size: 26),
            const SizedBox(height: AppSpacing.s2),
            AppText(
              name,
              variant: TextVariant.bodyXs,
              color: TextColorToken.secondary,
              align: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final hot = label.toUpperCase() == 'HOT';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: hot ? AppColors.feedbackErrorIcon : AppColors.textBrand,
        borderRadius: AppRadius.brFull,
      ),
      child: AppText(
        label.toUpperCase(),
        variant: TextVariant.labelXs,
        weight: TextWeight.bold,
        color: TextColorToken.onBrand,
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.backgroundSurfaceRaised,
        borderRadius: AppRadius.brXl,
      ),
    );
  }
}
