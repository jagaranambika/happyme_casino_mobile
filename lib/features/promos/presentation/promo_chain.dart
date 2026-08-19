// Port of the promo-popup sequencing in Lobby.tsx.
//
// Two distinct behaviours, which is the part that is easy to get wrong:
//
//  • Daily Missions opens on EVERY lobby visit, once the profile gate is ready.
//  • The chain that follows it — Weekly Subscription → Invite → GC Loyalty —
//    runs at most once per calendar day.
//
// A first-time player sees How to Play first, which then hands off to Daily
// Missions. Opening a popup from the rail is isolated: no chain follows.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../auth/presentation/providers/auth_providers.dart';
import '../data/promo_prefs.dart';
import 'providers/promo_providers.dart';
import 'widgets/promo_popups.dart';
import 'widgets/promo_sheet.dart';

/// Which popup the rail asks for, bypassing the chain.
enum PromoKind { howToPlay, dailyMissions, weekly, invite, gcLoyalty, rewardExtra }

/// Drives the automatic popup sequence for the lobby.
///
/// Mount one of these above the lobby content; it opens nothing until the
/// profile gate is ready, exactly as the web waits on
/// `profileLoaded && nicknameReady`.
class PromoChain extends ConsumerStatefulWidget {
  const PromoChain({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PromoChain> createState() => _PromoChainState();
}

class _PromoChainState extends ConsumerState<PromoChain> {
  /// Guards against the sequence restarting on every rebuild.
  bool _started = false;

  /// True only while the once-a-day chain is running, so closing a popup
  /// advances to the next. Rail-triggered opens leave it false.
  bool _chainActive = false;

  PromoPrefs get _prefs => ref.read(promoPrefsProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStart());
  }

  /// The web gates on a loaded profile with a nickname; the same signal here
  /// is a resolved profile on an authenticated session.
  bool get _gateReady {
    final auth = ref.read(authControllerProvider);
    return auth.isAuthenticated && auth.profile != null;
  }

  Future<void> _maybeStart() async {
    if (_started || !mounted || !_gateReady) return;
    _started = true;

    if (!_prefs.visitedHowToPlay) {
      await _openHowToPlay();
      return;
    }
    await _openDailyMissions(primary: true);
  }

  // ── Steps ───────────────────────────────────────────────────────────────────

  /// Shows one sheet and waits for it to be fully gone.
  ///
  /// The extra frame matters: pushing the next sheet in the same frame the
  /// previous one pops leaves the outgoing route still animating, and the
  /// incoming sheet gets torn down with it — which silently ended the chain
  /// after the first step.
  Future<void> _show(Widget child, {bool dismissible = true}) async {
    if (!mounted) return;
    await showPromoSheet(context, child: child, dismissible: dismissible);
    if (!mounted) return;
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> _openHowToPlay() async {
    await _show(HowToPlayPopup(onClose: () {}), dismissible: false);
    // Closing it — by button or scrim — counts as visited, then leads on.
    await _prefs.markHowToPlayVisited();
    await _openDailyMissions(primary: true);
  }

  /// [primary] marks the automatic open, so the chain follows when it closes.
  Future<void> _openDailyMissions({required bool primary}) async {
    await _show(DailyMissionsPopup(onClose: () {}));
    if (!primary) return;
    await _runDailyChain();
  }

  /// Weekly → Invite → GC Loyalty, at most once per calendar day.
  Future<void> _runDailyChain() async {
    final today = PromoPrefs.todayKey();
    if (_prefs.promosShownOn(today)) return;
    await _prefs.markPromosShown(today);

    _chainActive = true;
    await _openWeekly();
  }

  Future<void> _openWeekly() async {
    await _show(WeeklySubscriptionPopup(onClose: () {}));
    if (_chainActive && mounted) await _openInvite();
  }

  Future<void> _openInvite() async {
    var claimed = false;
    await _show(
      InviteFriendPopup(
        onClose: () {},
        onClaim: (code) {
          claimed = true;
          _chainActive = false;
          context.go('${AppRoutes.referral}?referralCode=$code');
        },
      ),
    );
    // Following the referral link leaves the lobby; do not stack another sheet.
    if (claimed) return;
    if (_chainActive && mounted) await _openGcLoyalty();
  }

  Future<void> _openGcLoyalty() async {
    await _show(GcLoyaltyPopup(onClose: () {}));
    _chainActive = false; // chain ends
  }

  @override
  Widget build(BuildContext context) {
    // Re-check the gate as the profile resolves after sign-in.
    ref.listen(authControllerProvider, (_, __) {
      if (!_started) _maybeStart();
    });
    return widget.child;
  }
}

/// Opens one popup on demand, with no chaining — the rail's behaviour.
Future<void> openPromo(
  BuildContext context,
  WidgetRef ref,
  PromoKind kind,
) {
  final prefs = ref.read(promoPrefsProvider);

  return switch (kind) {
    PromoKind.howToPlay => showPromoSheet(
        context,
        child: HowToPlayPopup(onClose: () {}),
      ),
    PromoKind.dailyMissions => showPromoSheet(
        context,
        child: DailyMissionsPopup(onClose: () {}),
      ),
    PromoKind.weekly => showPromoSheet(
        context,
        child: WeeklySubscriptionPopup(onClose: () {}),
      ),
    PromoKind.invite => showPromoSheet(
        context,
        child: InviteFriendPopup(
          onClose: () {},
          onClaim: (code) =>
              context.go('${AppRoutes.referral}?referralCode=$code'),
        ),
      ),
    PromoKind.gcLoyalty => showPromoSheet(
        context,
        child: GcLoyaltyPopup(onClose: () {}),
      ),
    PromoKind.rewardExtra => showPromoSheet(
        context,
        child: RewardExtraPopup(
          onDismiss: () => prefs.markRewardExtraPrompted(),
        ),
      ),
  };
}
