// The six lobby popups, each on the shared PromoSheet overlay.
//
// Copy and reward figures follow the web modals; where a modal is a long
// desktop layout (Daily Missions' task board, the subscription plan grid) the
// mobile version keeps the same data and CTA but stacks it.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../data/promo_models.dart';
import '../providers/promo_providers.dart';
import 'promo_sheet.dart';

// ── How to Play ───────────────────────────────────────────────────────────────

class HowToPlayPopup extends StatelessWidget {
  const HowToPlayPopup({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return PromoSheet(
      title: 'How to Play',
      subtitle: 'You can play our games in standard mode with Gold Coins or '
          'in promotional mode with Sweep Coins.',
      heroAsset: 'assets/images/coins/coin-box-get-coin.png',
      heroIcon: Icons.help_outline,
      primaryLabel: 'Learn More',
      onPrimary: () {
        Navigator.of(context).pop();
        onClose();
      },
      footnote: 'Sweep Coins are always FREE',
      body: const Column(
        children: [
          _CoinCard(
            title: 'Gold Coins',
            description: 'Free play currency. Use for fun across all games.',
            badge: 'FREE TO PLAY',
            gold: true,
          ),
          SizedBox(height: AppSpacing.s3),
          _CoinCard(
            title: 'Sweep Coins',
            description:
                'Redeemable for real prizes. Won through promotions.',
            badge: 'WIN PRIZES',
            gold: false,
          ),
        ],
      ),
    );
  }
}

class _CoinCard extends StatelessWidget {
  const _CoinCard({
    required this.title,
    required this.description,
    required this.badge,
    required this.gold,
  });

  final String title;
  final String description;
  final String badge;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final color = gold ? AppColors.brandHappyGold : AppColors.textBrand;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurfaceRaised,
        borderRadius: AppRadius.brXxl,
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
      ),
      child: Column(
        children: [
          Icon(Icons.monetization_on, size: 40, color: color),
          const SizedBox(height: AppSpacing.s3),
          AppText(
            title,
            variant: TextVariant.headingH5,
            weight: TextWeight.bold,
            color: gold ? TextColorToken.accent : TextColorToken.brand,
          ),
          const SizedBox(height: AppSpacing.s1),
          AppText(
            description,
            variant: TextVariant.bodySm,
            color: TextColorToken.secondary,
            align: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s3),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: AppRadius.brFull,
            ),
            child: AppText(
              badge,
              variant: TextVariant.labelXs,
              weight: TextWeight.bold,
              color: gold ? TextColorToken.accent : TextColorToken.brand,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Daily Missions ────────────────────────────────────────────────────────────

class DailyMissionsPopup extends ConsumerWidget {
  const DailyMissionsPopup({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missions =
        ref.watch(dailyMissionsProvider).valueOrNull ?? DailyMissions.empty;

    return PromoSheet(
      title: 'Daily Mission',
      subtitle: 'Complete tasks today to earn up to '
          'SC ${missions.maxRewardSc} and GC ${missions.maxRewardGc}.',
      heroIcon: Icons.military_tech,
      primaryLabel: 'Continue',
      onPrimary: () {
        Navigator.of(context).pop();
        onClose();
      },
      footnote: missions.disclaimer.isEmpty ? null : missions.disclaimer,
      initialSize: 0.82,
      body: missions.sections.isEmpty
          ? const AppText(
              'No missions available right now. Check back soon!',
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final section in missions.sections) ...[
                  AppText(
                    section.title,
                    variant: TextVariant.labelMd,
                    weight: TextWeight.bold,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  for (final task in section.tasks) ...[
                    _TaskRow(task: task),
                    const SizedBox(height: AppSpacing.s2),
                  ],
                  const SizedBox(height: AppSpacing.s3),
                ],
              ],
            ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task});

  final MissionTask task;

  @override
  Widget build(BuildContext context) {
    final reward = [
      if ((task.rewardGc ?? 0) > 0) 'GC ${task.rewardGc}',
      if ((task.rewardSc ?? 0) > 0) 'SC ${task.rewardSc}',
    ].join(' + ');

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurfaceRaised,
        borderRadius: AppRadius.brXl,
        border: Border.all(
          color: task.claimable
              ? AppColors.textBrand
              : AppColors.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  task.label,
                  variant: TextVariant.bodySm,
                  weight: TextWeight.semibold,
                ),
              ),
              if (task.claimed)
                const AppText(
                  'Claimed',
                  variant: TextVariant.labelXs,
                  color: TextColorToken.tertiary,
                )
              else if (task.claimable)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s2,
                    vertical: 2,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.textBrand,
                    borderRadius: AppRadius.brFull,
                  ),
                  child: const AppText(
                    'CLAIMABLE',
                    variant: TextVariant.labelXs,
                    weight: TextWeight.bold,
                    color: TextColorToken.onBrand,
                  ),
                ),
            ],
          ),
          if (task.target > 0) ...[
            const SizedBox(height: AppSpacing.s2),
            ClipRRect(
              borderRadius: AppRadius.brFull,
              child: LinearProgressIndicator(
                value: task.fraction,
                minHeight: 6,
                backgroundColor: AppColors.backgroundSurfaceSunken,
                valueColor: const AlwaysStoppedAnimation(AppColors.textBrand),
              ),
            ),
            const SizedBox(height: AppSpacing.s1),
            Row(
              children: [
                Expanded(
                  child: AppText(
                    '${task.progress} / ${task.target}',
                    variant: TextVariant.bodyXs,
                    color: TextColorToken.tertiary,
                  ),
                ),
                if (reward.isNotEmpty)
                  AppText(
                    reward,
                    variant: TextVariant.labelXs,
                    weight: TextWeight.bold,
                    color: TextColorToken.accent,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ── Weekly Subscription ───────────────────────────────────────────────────────

class WeeklySubscriptionPopup extends ConsumerWidget {
  const WeeklySubscriptionPopup({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(subscriptionPlansProvider).valueOrNull ?? const [];

    return PromoSheet(
      title: 'Weekly Subscription',
      subtitle: 'Subscribe once, get rewarded every day for 7 days',
      heroIcon: Icons.calendar_month,
      primaryLabel: 'View plans',
      onPrimary: () {
        Navigator.of(context).pop();
        onClose();
        context.go(AppRoutes.weeklySubscription);
      },
      secondaryLabel: 'Maybe later',
      onSecondary: () {
        Navigator.of(context).pop();
        onClose();
      },
      footnote: 'Recurring billing notice: your subscription automatically '
          'renews until cancelled. No purchase necessary to receive Sweeps '
          'Coins.',
      body: Column(
        children: [
          if (plans.isEmpty)
            const AppText(
              'Plans are unavailable right now.',
              variant: TextVariant.bodySm,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            )
          else
            for (final plan in plans.take(3)) ...[
              _PlanRow(plan: plan),
              const SizedBox(height: AppSpacing.s2),
            ],
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.plan});

  final Map<String, dynamic> plan;

  @override
  Widget build(BuildContext context) {
    final name = plan['name']?.toString() ?? 'Plan';
    final price = plan['price_usd'] ?? plan['priceUsd'];
    final sc = plan['total_sweep_coins'] ?? plan['sweep_coins'] ?? plan['sc'];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurfaceRaised,
        borderRadius: AppRadius.brXl,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  name,
                  variant: TextVariant.labelMd,
                  weight: TextWeight.bold,
                ),
                if (sc != null)
                  AppText(
                    'Total cycle Bonus SC $sc',
                    variant: TextVariant.bodyXs,
                    color: TextColorToken.secondary,
                  ),
              ],
            ),
          ),
          if (price != null)
            AppText(
              '\$$price',
              variant: TextVariant.labelMd,
              weight: TextWeight.bold,
              color: TextColorToken.accent,
            ),
        ],
      ),
    );
  }
}

// ── Invite Friend ─────────────────────────────────────────────────────────────

class InviteFriendPopup extends ConsumerWidget {
  const InviteFriendPopup({
    super.key,
    required this.onClose,
    required this.onClaim,
  });

  final VoidCallback onClose;
  final ValueChanged<String> onClaim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final referral =
        ref.watch(referralProfileProvider).valueOrNull ?? ReferralProfile.empty;

    return PromoSheet(
      title: 'Refer a Friend',
      subtitle: 'The more friends you invite, the bigger your bonuses',
      heroIcon: Icons.group_add,
      primaryLabel: 'View Details',
      onPrimary: referral.code.isEmpty
          ? null
          : () {
              Navigator.of(context).pop();
              onClaim(referral.code);
            },
      secondaryLabel: 'Close',
      onSecondary: () {
        Navigator.of(context).pop();
        onClose();
      },
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: PromoReward(
                  amount: '${referral.invited}',
                  caption: 'FRIENDS INVITED',
                  gold: true,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: PromoReward(
                  amount: '${referral.qualified}',
                  caption: 'QUALIFIED',
                  gold: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          if (referral.code.isNotEmpty)
            _CopyRow(label: 'Promo Code', value: referral.code),
          if (referral.link.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s3),
            _CopyRow(label: 'Referral Link', value: referral.link),
          ],
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          variant: TextVariant.labelSm,
          weight: TextWeight.semibold,
          color: TextColorToken.secondary,
        ),
        const SizedBox(height: AppSpacing.s2),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s2,
            AppSpacing.s2,
            AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: AppColors.backgroundSurfaceSunken,
            borderRadius: AppRadius.brXl,
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  value,
                  variant: TextVariant.bodySm,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy,
                    size: 16, color: AppColors.textBrand),
                tooltip: 'Copy $label',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: value));
                  if (!context.mounted) return;
                  AppToast.show(
                    context,
                    title: '$label copied',
                    variant: ToastVariant.success,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── GC Loyalty Bonus ──────────────────────────────────────────────────────────

class GcLoyaltyPopup extends ConsumerWidget {
  const GcLoyaltyPopup({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(gcLoyaltyProvider).valueOrNull ?? const {};
    final data = status['data'];
    final bonusSc = data is Map ? data['bonus_sc'] ?? data['bonusSc'] : null;

    return PromoSheet(
      title: 'GC Loyalty Bonus',
      subtitle: 'Bonus SC amount updates as you purchase GC',
      heroIcon: Icons.workspace_premium,
      primaryLabel: 'View Details',
      onPrimary: () {
        Navigator.of(context).pop();
        onClose();
        context.go(AppRoutes.gcLoyaltyBonus);
      },
      secondaryLabel: 'Close',
      onSecondary: () {
        Navigator.of(context).pop();
        onClose();
      },
      body: PromoReward(
        amount: 'SC ${bonusSc ?? '0'}',
        caption: 'YOUR BONUS SC',
        gold: false,
      ),
    );
  }
}

// ── Reward Extra offer ────────────────────────────────────────────────────────

class RewardExtraPopup extends ConsumerWidget {
  const RewardExtraPopup({super.key, required this.onDismiss});

  /// Dismissing persists the "already prompted" flag — it never auto-shows
  /// again, matching the web.
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(rewardExtraPlansProvider).valueOrNull ?? const [];
    final maxSc = plans.isEmpty
        ? null
        : plans
            .map((p) => p['max_bonus_sc'] ?? p['bonus_sc'] ?? 0)
            .map((v) => num.tryParse(v.toString()) ?? 0)
            .reduce((a, b) => a > b ? a : b);

    return PromoSheet(
      title: 'Reward Extra',
      subtitle: 'Boost the Bonus SC you earn on future GC purchases.',
      heroIcon: Icons.auto_awesome,
      primaryLabel: 'View Details',
      onPrimary: () {
        Navigator.of(context).pop();
        onDismiss();
        context.go(AppRoutes.rewardExtra);
      },
      secondaryLabel: 'Maybe later',
      onSecondary: () {
        Navigator.of(context).pop();
        onDismiss();
      },
      footnote: 'Bonus Sweeps Coins are a free promotional award. No purchase '
          'necessary. See Terms & Conditions for full details, restrictions, '
          'and Free Entry Methods.',
      body: PromoReward(
        amount: 'SC ${maxSc ?? '—'}',
        caption: 'BONUS SC TOTAL — MAXIMUM POSSIBLE',
        gold: false,
      ),
    );
  }
}
