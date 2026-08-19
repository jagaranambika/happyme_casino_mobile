// Port of src/components/Navbar.tsx. The header is the clearest signed-in /
// signed-out difference in the lobby: browsing players get conversion CTAs,
// signed-in players get their wallet and account controls.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/wallet_models.dart';
import '../providers/coin_provider.dart';
import '../providers/lobby_providers.dart';

class LobbyHeader extends ConsumerWidget {
  const LobbyHeader({super.key, this.onMenuTap});

  final VoidCallback? onMenuTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authControllerProvider).isAuthenticated;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s3,
        AppSpacing.s4,
        AppSpacing.s2,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Flexible so a wide fallback (or a future longer lockup) shrinks
              // instead of pushing the actions off-screen.
              const Flexible(child: _Wordmark()),
              const SizedBox(width: AppSpacing.s2),
              const Spacer(),
              if (signedIn)
                _SignedInActions(onMenuTap: onMenuTap)
              else
                const _SignedOutActions(),
            ],
          ),
          // The wallet strip needs the full width on a phone, so unlike web —
          // where it sits inline in the centre — it drops to its own row.
          if (signedIn) ...[
            const SizedBox(height: AppSpacing.s3),
            const _WalletStrip(),
          ],
        ],
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(AppRoutes.dashboard),
      child: Image.asset(
        'assets/images/logo.png',
        height: 34,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const AppText(
          'HappyMe',
          variant: TextVariant.labelLg,
          color: TextColorToken.brand,
          weight: TextWeight.bold,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Signed out: the two conversion CTAs, matching DashboardPage's header
/// `actions` prop.
class _SignedOutActions extends StatelessWidget {
  const _SignedOutActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Web shows a "Need Help?" text link; at phone width it collapses to
        // the same circled question mark without the label.
        _IconCard(
          icon: Icons.help_outline,
          semanticLabel: 'Need help',
          onTap: () => context.go(AppRoutes.support),
        ),
        const SizedBox(width: AppSpacing.s2),
        AppButton(
          label: 'Log In',
          size: AppButtonSize.sm,
          variant: AppButtonVariant.secondary,
          onPressed: () => context.go(AppRoutes.login),
        ),
        const SizedBox(width: AppSpacing.s2),
        AppButton(
          label: 'Sign Up',
          size: AppButtonSize.sm,
          onPressed: () => context.go(AppRoutes.register),
        ),
      ],
    );
  }
}

class _SignedInActions extends ConsumerWidget {
  const _SignedInActions({this.onMenuTap});

  final VoidCallback? onMenuTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _IconCard(icon: Icons.notifications, semanticLabel: 'Notifications'),
        const SizedBox(width: AppSpacing.s2),
        _IconCard(
          icon: Icons.menu,
          semanticLabel: 'Menu',
          // Opens the SidePanel drawer on the enclosing Scaffold.
          onTap: onMenuTap ?? () => Scaffold.of(context).openEndDrawer(),
        ),
      ],
    );
  }
}

class _IconCard extends StatelessWidget {
  const _IconCard({required this.icon, required this.semanticLabel, this.onTap});

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.actionSecondaryDefault,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: AppColors.textPrimary, semanticLabel: semanticLabel),
        ),
      ),
    );
  }
}

/// GC / SC balances plus the Get Coins button.
class _WalletStrip extends ConsumerWidget {
  const _WalletStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance =
        ref.watch(walletBalanceProvider).valueOrNull ?? WalletBalance.zero;

    final selected = ref.watch(selectedCoinProvider);

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.backgroundSurfaceSunken,
              borderRadius: AppRadius.brFull,
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Balance(
                    label: 'GC',
                    value: balance.gold,
                    color: AppColors.brandHappyGold,
                    active: selected == CoinKind.gold,
                    onTap: () => ref
                        .read(selectedCoinProvider.notifier)
                        .state = CoinKind.gold,
                  ),
                ),
                Expanded(
                  child: _Balance(
                    label: 'SC',
                    value: balance.sweep,
                    color: AppColors.textBrand,
                    active: selected == CoinKind.sweep,
                    onTap: () => ref
                        .read(selectedCoinProvider.notifier)
                        .state = CoinKind.sweep,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        AppButton(
          label: 'Get Coins',
          size: AppButtonSize.sm,
          // Navbar.tsx swaps the button treatment with the selected coin.
          variant: selected == CoinKind.gold
              ? AppButtonVariant.accent
              : AppButtonVariant.primary,
          icon: const Icon(Icons.account_balance_wallet, size: 16),
          onPressed: () => context.go(AppRoutes.buyCoins),
        ),
      ],
    );
  }
}

/// One segment of the switcher. The selected one gets the filled pill and a
/// coloured ring; the other stays transparent with secondary text.
class _Balance extends StatelessWidget {
  const _Balance({
    required this.label,
    required this.value,
    required this.color,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      button: true,
      child: Material(
        color: active
            ? AppColors.backgroundSurfaceRaised
            : Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brFull,
          side: BorderSide(
            color: active ? color : Colors.transparent,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s2,
              vertical: AppSpacing.s2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.monetization_on,
                  size: 16,
                  color: active ? color : AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.s1),
                Flexible(
                  child: AppText(
                    '$label $value',
                    variant: TextVariant.labelSm,
                    weight: active ? TextWeight.bold : TextWeight.regular,
                    color: active
                        ? TextColorToken.primary
                        : TextColorToken.tertiary,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


