// Port of src/components/SidePanel.tsx — the account drawer behind the header's
// hamburger.
//
// Web slides a 340px panel in from the right under the navbar; on mobile this
// is an end Drawer, which gives the same right-edge slide, scrim, swipe-to-close
// and back-button handling for free.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/wallet_models.dart';
import '../providers/coin_provider.dart';
import '../providers/lobby_providers.dart';

class SidePanel extends ConsumerStatefulWidget {
  const SidePanel({super.key});

  @override
  ConsumerState<SidePanel> createState() => _SidePanelState();
}

class _SidePanelState extends ConsumerState<SidePanel> {
  bool _idCopied = false;
  bool _soundOn = true;

  void _go(String route) {
    Navigator.of(context).pop(); // close the drawer first, as onClose() does
    context.go(route);
  }

  Future<void> _copyId(String id) async {
    await Clipboard.setData(ClipboardData(text: id));
    if (!mounted) return;
    setState(() => _idCopied = true);
    // Web resets the tick after 2s.
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _idCopied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final profile = auth.profile;
    final balance =
        ref.watch(walletBalanceProvider).valueOrNull ?? WalletBalance.zero;

    final name = profile?.greetingName ?? 'there';
    final publicId = profile?.publicUserId;

    return Drawer(
      backgroundColor: AppColors.backgroundSurface,
      width: 340,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s3,
                AppSpacing.s5,
                AppSpacing.s3,
                0,
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              'Hello, $name',
                              variant: TextVariant.headingH4,
                              weight: TextWeight.bold,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (publicId != null) ...[
                              const SizedBox(height: 2),
                              InkWell(
                                onTap: () => _copyId(publicId),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: AppText(
                                        'ID: $publicId',
                                        variant: TextVariant.labelSm,
                                        color: TextColorToken.tertiary,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.s1),
                                    Icon(
                                      _idCopied ? Icons.check : Icons.copy,
                                      size: 14,
                                      color: _idCopied
                                          ? AppColors.feedbackSuccessIcon
                                          : AppColors.textTertiary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      _CloseButton(onTap: () => Navigator.of(context).pop()),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  _CoinsSwitcher(balance: balance),
                  const SizedBox(height: AppSpacing.s4),
                  Row(
                    children: [
                      Expanded(
                        child: _PillButton(
                          label: 'Get Coins',
                          background: AppColors.actionAccentDefault,
                          foreground: AppColors.textOnAccent,
                          onTap: () => _go(AppRoutes.buyCoins),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(
                        child: _PillButton(
                          label: 'Redeem',
                          background: AppColors.actionSecondaryDefault,
                          foreground: AppColors.textPrimary,
                          bordered: true,
                          onTap: () => _go(AppRoutes.redeem),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Menu ──
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s3,
                  AppSpacing.s4,
                  AppSpacing.s3,
                  AppSpacing.s6,
                ),
                children: [
                  _Section(
                    title: 'GAMES',
                    children: [
                      _MenuItem(
                        icon: Icons.home_outlined,
                        label: 'Home',
                        active: true,
                        onTap: () => _go(AppRoutes.dashboard),
                      ),
                      _Expandable(
                        icon: Icons.sports_esports_outlined,
                        label: 'All Games',
                        defaultOpen: true,
                        onTap: () => _go(AppRoutes.games),
                        children: [
                          _SubItem(
                            label: 'Revolver',
                            onTap: () =>
                                _go('${AppRoutes.games}?provider=revolver'),
                          ),
                          _SubItem(
                            label: 'Vegas',
                            onTap: () =>
                                _go('${AppRoutes.games}?provider=vegas'),
                          ),
                        ],
                      ),
                      _MenuItem(
                        icon: Icons.favorite_border,
                        label: 'Favourite',
                        onTap: () => _go(AppRoutes.favourites),
                      ),
                      _MenuItem(
                        icon: Icons.emoji_events_outlined,
                        label: 'Jackpot',
                        onTap: () => _go(AppRoutes.jackpot),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  _Section(
                    title: 'GENERAL',
                    children: [
                      _Expandable(
                        icon: Icons.person_outline,
                        label: 'My Account',
                        children: [
                          _SubItem(
                            label: 'Account History',
                            onTap: () => _go(AppRoutes.accountHistory),
                          ),
                          _SubItem(
                            label: 'Account Details',
                            onTap: () => _go(AppRoutes.accountDetails),
                          ),
                        ],
                      ),
                      _Expandable(
                        icon: Icons.verified_user_outlined,
                        label: 'Responsible Social Gameplay',
                        children: [
                          _SubItem(
                            label: 'Activity Reminder',
                            onTap: () => _go(AppRoutes.activityReminder),
                          ),
                          _SubItem(
                            label: 'Gameplay Limits',
                            onTap: () => _go(AppRoutes.gameplayLimits),
                          ),
                          _SubItem(
                            label: 'Access Restrictions',
                            onTap: () => _go(AppRoutes.accessRestrictions),
                          ),
                        ],
                      ),
                      _Expandable(
                        icon: Icons.public,
                        label: 'Gameplay',
                        children: [
                          _SubItem(
                            label: 'Gameplay History',
                            onTap: () => _go(AppRoutes.gameplayHistory),
                          ),
                          _SoundToggle(
                            value: _soundOn,
                            onChanged: (v) => setState(() => _soundOn = v),
                          ),
                        ],
                      ),
                      _MenuItem(
                        icon: Icons.notifications_none,
                        label: 'Push Notifications',
                        onTap: () => _go(AppRoutes.pushNotifications),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  _Section(
                    title: 'RESOURCES',
                    children: [
                      _Expandable(
                        icon: Icons.description_outlined,
                        label: 'Terms & Policy',
                        children: [
                          _SubItem(
                            label: 'Terms & Conditions',
                            // Web opens a PDF in a new tab; there is no bundled
                            // copy on mobile yet.
                            onTap: () => _unavailable('Terms & Conditions'),
                          ),
                          _SubItem(
                            label: 'Privacy Policy',
                            onTap: () => _unavailable('Privacy Policy'),
                          ),
                        ],
                      ),
                      _MenuItem(
                        icon: Icons.headset_mic_outlined,
                        label: 'Contact Us',
                        onTap: () => _go('${AppRoutes.support}?form=open'),
                      ),
                      _MenuItem(
                        icon: Icons.help_outline,
                        label: 'FAQ',
                        onTap: () => _go(AppRoutes.support),
                      ),
                      _MenuItem(
                        icon: Icons.mail_outline,
                        label: 'Request Postal Code',
                        onTap: () => _go(AppRoutes.requestPostalCode),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.s2),
                    child: Divider(color: AppColors.borderSubtle, height: 1),
                  ),
                  _MenuItem(
                    icon: Icons.logout,
                    label: 'Logout',
                    onTap: () async {
                      // Capture the router before awaiting — this widget is
                      // disposed by the drawer closing, so `context` is not
                      // safe to touch afterwards.
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      await ref
                          .read(authControllerProvider.notifier)
                          .signOut();
                      router.go(AppRoutes.login);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _unavailable(String what) {
    Navigator.of(context).pop();
    AppToast.show(
      context,
      title: '$what is not bundled yet',
      description: 'The web app links to a PDF; mobile needs its own copy.',
    );
  }
}

// ── Building blocks ───────────────────────────────────────────────────────────

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const SizedBox(
          width: 32,
          height: 32,
          child: Icon(Icons.close, size: 18, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

/// The sidebar variant of CoinsSwitcher: both balances stacked, the selected
/// one highlighted.
class _CoinsSwitcher extends ConsumerWidget {
  const _CoinsSwitcher({required this.balance});

  final WalletBalance balance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Shared with the header switcher, so the two never disagree.
    final selected = ref.watch(selectedCoinProvider);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s1),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurfaceSunken,
        borderRadius: AppRadius.brXl,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          _CoinRow(
            label: 'Gold Coins',
            value: balance.gold,
            color: AppColors.brandHappyGold,
            selected: selected == CoinKind.gold,
            onTap: () =>
                ref.read(selectedCoinProvider.notifier).state = CoinKind.gold,
          ),
          const SizedBox(height: 2),
          _CoinRow(
            label: 'Sweep Coins',
            value: balance.sweep,
            color: AppColors.textBrand,
            selected: selected == CoinKind.sweep,
            onTap: () =>
                ref.read(selectedCoinProvider.notifier).state = CoinKind.sweep,
          ),
        ],
      ),
    );
  }
}

class _CoinRow extends StatelessWidget {
  const _CoinRow({
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.backgroundSurfaceRaised : Colors.transparent,
      borderRadius: AppRadius.brLg,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3,
            vertical: AppSpacing.s2,
          ),
          child: Row(
            children: [
              Icon(Icons.monetization_on, size: 18, color: color),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: AppText(
                  label,
                  variant: TextVariant.labelSm,
                  color: TextColorToken.secondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppText(
                value,
                variant: TextVariant.labelSm,
                weight: TextWeight.bold,
              ),
              if (selected) ...[
                const SizedBox(width: AppSpacing.s2),
                const Icon(Icons.check_circle,
                    size: 16, color: AppColors.textBrand),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.bordered = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      clipBehavior: Clip.antiAlias,
      // `shape` carries the radius; Material asserts if both are set.
      shape: bordered
          ? const RoundedRectangleBorder(
              borderRadius: AppRadius.brFull,
              side: BorderSide(color: AppColors.borderDefault),
            )
          : const RoundedRectangleBorder(borderRadius: AppRadius.brFull),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 40,
          child: Center(
            child: Text(
              label,
              style: AppText.styleFor(
                TextVariant.labelSm,
                weight: TextWeight.bold,
              ).copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s1, 0, 0, AppSpacing.s1),
          child: Text(
            title,
            style: AppText.styleFor(
              TextVariant.labelXs,
              color: TextColorToken.tertiary,
            ).copyWith(letterSpacing: 0.8),
          ),
        ),
        ...children,
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? AppColors.backgroundBrandAlpha16 : Colors.transparent,
      clipBehavior: Clip.antiAlias,
      // `shape` carries the radius; Material asserts if both are set.
      shape: active
          ? const RoundedRectangleBorder(
              borderRadius: AppRadius.brXl,
              side: BorderSide(color: AppColors.borderBrandAlpha16),
            )
          : const RoundedRectangleBorder(borderRadius: AppRadius.brXl),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: active
                      ? AppColors.actionAccentDefault
                      : AppColors.textPrimary,
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: AppText(
                    label,
                    variant: TextVariant.labelMd,
                    weight: TextWeight.bold,
                    color: active
                        ? TextColorToken.accent
                        : TextColorToken.primary,
                    maxLines: 1,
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

/// Label navigates when `onTap` is given; the chevron alone toggles children —
/// exactly the split the web `Expandable` makes.
class _Expandable extends StatefulWidget {
  const _Expandable({
    required this.icon,
    required this.label,
    required this.children,
    this.onTap,
    this.defaultOpen = false,
  });

  final IconData icon;
  final String label;
  final List<Widget> children;
  final VoidCallback? onTap;
  final bool defaultOpen;

  @override
  State<_Expandable> createState() => _ExpandableState();
}

class _ExpandableState extends State<_Expandable> {
  late bool _open = widget.defaultOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: AppRadius.brXl,
                  onTap: widget.onTap ?? () => setState(() => _open = !_open),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                    child: Row(
                      children: [
                        Icon(widget.icon,
                            size: 22, color: AppColors.textPrimary),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: AppText(
                            widget.label,
                            variant: TextVariant.labelMd,
                            weight: TextWeight.bold,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                iconSize: 16,
                visualDensity: VisualDensity.compact,
                icon: AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 150),
                  child: const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.textTertiary),
                ),
                tooltip: _open ? 'Collapse' : 'Expand',
                onPressed: () => setState(() => _open = !_open),
              ),
            ],
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(left: 36, bottom: AppSpacing.s1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.children,
            ),
          ),
      ],
    );
  }
}

class _SubItem extends StatelessWidget {
  const _SubItem({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.brLg,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s2,
        ),
        child: AppText(
          label,
          variant: TextVariant.labelSm,
          color: TextColorToken.secondary,
        ),
      ),
    );
  }
}

class _SoundToggle extends StatelessWidget {
  const _SoundToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      child: Row(
        children: [
          const Expanded(
            child: AppText(
              'Sound',
              variant: TextVariant.labelSm,
              color: TextColorToken.secondary,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.actionPrimaryDefault,
          ),
        ],
      ),
    );
  }
}
