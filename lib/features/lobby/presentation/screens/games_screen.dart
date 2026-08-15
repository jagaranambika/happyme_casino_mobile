// Port of src/pages/Games.tsx — the full catalogue behind "All Games".
//
// Backed by the same GET /lobby/dashboard payload as the lobby rails, which is
// open to guests, so browsing works signed out. `?provider=` filters the list,
// matching the web's /games?provider=revolver | vegas links.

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

class GamesScreen extends ConsumerStatefulWidget {
  const GamesScreen({super.key, this.provider});

  /// `revolver`, `vegas`, `new`, `jackpot`, `slot`… or null for everything.
  final String? provider;

  @override
  ConsumerState<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends ConsumerState<GamesScreen> {
  late String? _provider = widget.provider;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Everything the payload knows about, de-duplicated by key. The rails
  /// overlap heavily, so a flat catalogue has to dedupe — same as the web
  /// `games` memo in useLobbyGames.
  List<LobbyGame> _catalogue(LobbySections s) {
    final seen = <String>{};
    final out = <LobbyGame>[];
    for (final rail in [
      s.allGames,
      s.featuredGames,
      s.hottestGames,
      s.newReleases,
      s.buyingFeatures,
      s.topGames,
      s.bestOfHappyMe,
      s.revolverGames,
    ]) {
      for (final game in rail) {
        if (seen.add(game.key)) out.add(game);
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(lobbySectionsProvider);
    final sections = async.valueOrNull ?? LobbySections.empty;
    final signedIn = ref.watch(authControllerProvider).isAuthenticated;

    var games = _catalogue(sections);
    if (_provider != null) {
      games = games
          .where((g) => g.provider.toLowerCase() == _provider!.toLowerCase())
          .toList();
    }
    final query = _search.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      games =
          games.where((g) => g.name.toLowerCase().contains(query)).toList();
    }

    final providers = {for (final g in _catalogue(sections)) g.provider}
      ..removeWhere((p) => p.isEmpty);

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        title: const AppText(
          'All Games',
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
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                0,
                AppSpacing.s4,
                AppSpacing.s3,
              ),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: AppText.styleFor(TextVariant.bodyMd),
                decoration: InputDecoration(
                  hintText: 'Search games',
                  hintStyle: AppText.styleFor(
                    TextVariant.bodyMd,
                    color: TextColorToken.tertiary,
                  ),
                  prefixIcon: const Icon(Icons.search,
                      color: AppColors.textTertiary, size: 20),
                  filled: true,
                  fillColor: AppColors.backgroundSurface,
                  border: const OutlineInputBorder(
                    borderRadius: AppRadius.brFull,
                    borderSide: BorderSide(color: AppColors.borderDefault),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: AppRadius.brFull,
                    borderSide: BorderSide(color: AppColors.borderDefault),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _provider == null,
                    onTap: () => setState(() => _provider = null),
                  ),
                  for (final p in providers) ...[
                    const SizedBox(width: AppSpacing.s2),
                    _FilterChip(
                      label: p[0].toUpperCase() + p.substring(1),
                      selected: _provider?.toLowerCase() == p.toLowerCase(),
                      onTap: () => setState(() => _provider = p),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Expanded(
              child: async.isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.textBrand),
                    )
                  : games.isEmpty
                      ? const Center(
                          child: AppText(
                            'No games match that filter.',
                            variant: TextVariant.bodyMd,
                            color: TextColorToken.secondary,
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s4,
                            0,
                            AppSpacing.s4,
                            AppSpacing.s8,
                          ),
                          itemCount: games.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: AppSpacing.s3,
                            crossAxisSpacing: AppSpacing.s3,
                            childAspectRatio: 239 / 299,
                          ),
                          itemBuilder: (_, i) => GameCard(
                            game: games[i],
                            onTap: () {
                              // Guests are sent to sign in first, as
                              // useLobbyGames.playGame does.
                              if (!signedIn) {
                                context.go(AppRoutes.login);
                                return;
                              }
                              _comingSoon(context, games[i].name);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.actionPrimaryDefault
          : AppColors.actionSecondaryDefault,
      borderRadius: AppRadius.brFull,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s2,
          ),
          child: AppText(
            label,
            variant: TextVariant.labelSm,
            weight: selected ? TextWeight.bold : TextWeight.regular,
            color: selected ? TextColorToken.onBrand : TextColorToken.secondary,
          ),
        ),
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
              'Game launch is not wired to the backend yet.',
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
