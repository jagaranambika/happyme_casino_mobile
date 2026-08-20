// Port of src/pages/BuyCoins.tsx + components/modal/BuyCoins/* — the Get Coins
// page at /buy-coins.
//
// Three pill tabs; only "Buy Gold Coins" is data-backed today, from
// GET /coin-packages. Checkout itself (/payin) is not ported, so Buy hands off
// to that placeholder rather than pretending to charge anyone.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../data/wallet_models.dart';
import '../providers/wallet_providers.dart';
import '../widgets/daily_bonus_tab.dart';
import '../widgets/play_for_free_tab.dart';

enum _Tab { buy, daily, free }

extension on _Tab {
  String get label => switch (this) {
        _Tab.buy => 'Buy Gold Coins',
        _Tab.daily => 'Daily Bonus',
        _Tab.free => 'Play For Free',
      };
}

class BuyCoinsScreen extends ConsumerStatefulWidget {
  const BuyCoinsScreen({super.key});

  @override
  ConsumerState<BuyCoinsScreen> createState() => _BuyCoinsScreenState();
}

class _BuyCoinsScreenState extends ConsumerState<BuyCoinsScreen> {
  _Tab _active = _Tab.buy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        title: const AppText(
          'Get Coins',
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
                AppSpacing.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppText(
                    'Complete tasks, earn free Bonus SC',
                    variant: TextVariant.bodySm,
                    color: TextColorToken.secondary,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  // Pill tab bar. Labels are long, so it scrolls rather than
                  // squeezing three of them into a phone width.
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSurfaceRaised,
                      borderRadius: AppRadius.brFull,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final tab in _Tab.values)
                            _TabPill(
                              label: tab.label,
                              selected: _active == tab,
                              onTap: () => setState(() => _active = tab),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (_active) {
                _Tab.buy => const _BuyGoldCoins(),
                _Tab.daily => const DailyBonusTab(),
                _Tab.free => PlayForFreeTab(
                    onOpenDailyBonus: () =>
                        setState(() => _active = _Tab.daily),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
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
      color: selected ? AppColors.actionPrimaryDefault : Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s5,
            vertical: AppSpacing.s3,
          ),
          child: AppText(
            label,
            variant: TextVariant.labelMd,
            weight: TextWeight.bold,
            color:
                selected ? TextColorToken.onBrand : TextColorToken.secondary,
          ),
        ),
      ),
    );
  }
}

// ── Buy Gold Coins ────────────────────────────────────────────────────────────

class _BuyGoldCoins extends ConsumerWidget {
  const _BuyGoldCoins();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(coinPackagesProvider);

    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.textBrand),
      ),
      error: (_, __) => _Message(
        icon: Icons.cloud_off,
        title: 'Packages could not be loaded',
        body: 'Pull down to try again.',
        onRetry: () => ref.invalidate(coinPackagesProvider),
      ),
      data: (packages) {
        if (packages.isEmpty) {
          return const _Message(
            icon: Icons.inventory_2_outlined,
            title: 'No packages available',
            body: 'Check back shortly.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.refresh(coinPackagesProvider.future),
          color: AppColors.textBrand,
          backgroundColor: AppColors.backgroundSurface,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              0,
              AppSpacing.s4,
              AppSpacing.s8,
            ),
            itemCount: packages.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.s3,
              crossAxisSpacing: AppSpacing.s3,
              // Tall enough for badge + both currencies + price + button.
              mainAxisExtent: 226,
            ),
            itemBuilder: (_, i) => _PackageCard(item: packages[i]),
          ),
        );
      },
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.item});

  final CoinPackageFull item;

  @override
  Widget build(BuildContext context) {
    final original = item.originalPriceFormatted;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXl,
        border: Border.all(
          color: item.isFeatured
              ? AppColors.textBrand
              : AppColors.borderDefault,
          width: item.isFeatured ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 22,
            child: item.badgeLabel == null
                ? null
                : Container(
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
          ),
          const Spacer(),
          Row(
            children: [
              const Icon(Icons.monetization_on,
                  size: 18, color: AppColors.brandHappyGold),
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
          Row(
            children: [
              const Icon(Icons.monetization_on,
                  size: 16, color: AppColors.textBrand),
              const SizedBox(width: AppSpacing.s1),
              Expanded(
                child: AppText(
                  '+ SC ${item.sweepFormatted} free',
                  variant: TextVariant.bodyXs,
                  color: TextColorToken.brand,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            children: [
              Flexible(
                child: AppText(
                  item.priceFormatted,
                  variant: TextVariant.labelLg,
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
            onPressed: () => context.go(
              Uri(
                path: AppRoutes.payin,
                queryParameters: {
                  'amount': '${item.priceUsd}',
                  'gc': '${item.goldCoins}',
                  'sc': '${item.sweepCoins}',
                  'description': item.name ?? 'Coin package',
                },
              ).toString(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.s4),
            AppText(
              title,
              variant: TextVariant.headingH5,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            AppText(
              body,
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: 'Try again',
                variant: AppButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
