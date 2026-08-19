// Port of components/modal/BuyCoins/DailyBonus.tsx + DailyRewardCarousel.
//
// Hero, three stat tiles, the streak calendar and the claim button. Backed by
// GET /bonus/status and POST /bonus/claim — neither is deployed on dev yet, so
// a 404 renders an explicit unavailable state instead of an empty calendar.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../data/daily_bonus.dart';
import '../../data/wallet_models.dart';
import '../providers/wallet_providers.dart';

class DailyBonusTab extends ConsumerStatefulWidget {
  const DailyBonusTab({super.key});

  @override
  ConsumerState<DailyBonusTab> createState() => _DailyBonusTabState();
}

class _DailyBonusTabState extends ConsumerState<DailyBonusTab> {
  bool _claiming = false;

  Future<void> _claim() async {
    setState(() => _claiming = true);
    try {
      final claimed = await ref.read(claimDailyBonusProvider)();
      if (!mounted) return;
      AppToast.show(
        context,
        title: claimed ? 'Reward claimed' : 'Daily Bonus is not live yet',
        description: claimed
            ? 'Your daily reward has been added to your balance.'
            : 'The backend route for claiming is not deployed yet.',
        variant: claimed ? ToastVariant.success : ToastVariant.warning,
      );
    } catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Error claiming daily login bonus',
        description: e.toString(),
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _claiming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(dailyBonusProvider);

    return async.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.textBrand),
      ),
      error: (_, __) => const _Unavailable(
        title: 'Daily Bonus could not be loaded',
        body: 'Try again shortly.',
      ),
      data: (status) {
        // null == the route 404s, i.e. the feature is not deployed.
        final live = status != null;
        final s = status ?? DailyBonusStatus.empty;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            0,
            AppSpacing.s4,
            AppSpacing.s8,
          ),
          children: [
            const _Hero(),
            const SizedBox(height: AppSpacing.s5),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    value: '${s.claimedDays}',
                    label: 'DAY STREAK',
                    accent: true,
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: _Stat(
                    value: '${s.remainingDays < 0 ? 0 : s.remainingDays}',
                    label: 'DAYS LEFT',
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: _Stat(
                    value: formatThousands(s.goldEarned),
                    label: 'GC EARNED',
                    accent: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s5),

            if (!live)
              const _Unavailable(
                title: 'Daily Bonus is not live yet',
                body:
                    'GET /bonus/status is not deployed on this environment. '
                    'The screen is wired and will fill in as soon as it is.',
              )
            else if (s.days.isEmpty)
              const _Unavailable(
                title: 'No streak configured',
                body: 'The bonus calendar is empty for this account.',
              )
            else
              _RewardCalendar(status: s),

            const SizedBox(height: AppSpacing.s6),
            AppButton(
              label: s.alreadyClaimedToday
                  ? 'Already claimed today'
                  : "Claim Today's Reward",
              fullWidth: true,
              loading: _claiming,
              onPressed:
                  (_claiming || s.alreadyClaimedToday) ? null : _claim,
            ),
          ],
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brXl,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/coins/bonus-bg.png',
              fit: BoxFit.cover,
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
                  colors: <Color>[
                    AppColors.backgroundCanvas.withValues(alpha: 0.9),
                    AppColors.backgroundCanvas.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(AppSpacing.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText(
                  "Don't Miss a Day",
                  variant: TextVariant.headingH3,
                  weight: TextWeight.bold,
                ),
                SizedBox(height: AppSpacing.s2),
                FractionallySizedBox(
                  widthFactor: 0.8,
                  alignment: Alignment.centerLeft,
                  child: AppText(
                    'Check in daily to unlock up to 50,000 GC over 30 days. '
                    'Your streak matters.',
                    variant: TextVariant.bodySm,
                    color: TextColorToken.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    this.accent = false,
  });

  final String value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
      decoration: const BoxDecoration(
        color: AppColors.backgroundSurfaceRaised,
        borderRadius: AppRadius.brLg,
      ),
      child: Column(
        children: [
          AppText(
            value,
            variant: TextVariant.headingH4,
            weight: TextWeight.bold,
            color: accent ? TextColorToken.accent : TextColorToken.primary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s1),
          AppText(
            label,
            variant: TextVariant.labelXs,
            color: TextColorToken.tertiary,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// The streak calendar. Web scrolls a carousel centred on today; a wrapping
/// grid suits a phone better and shows more of the run at once.
class _RewardCalendar extends StatelessWidget {
  const _RewardCalendar({required this.status});

  final DailyBonusStatus status;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s2,
      runSpacing: AppSpacing.s2,
      children: [
        for (final day in status.days)
          _RewardTile(
            day: day,
            isToday: day.dayNumber == status.currentDayNumber,
          ),
      ],
    );
  }
}

class _RewardTile extends StatelessWidget {
  const _RewardTile({required this.day, required this.isToday});

  final DailyBonusDay day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final coinColor =
        day.coin == BonusCoin.gold ? AppColors.brandHappyGold : AppColors.textBrand;

    return Container(
      width: 78,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.s3,
        horizontal: AppSpacing.s2,
      ),
      decoration: BoxDecoration(
        color: isToday
            ? AppColors.backgroundAccentAlpha16
            : AppColors.backgroundSurface,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: isToday ? AppColors.textAccent : AppColors.borderSubtle,
        ),
      ),
      child: Column(
        children: [
          AppText(
            isToday ? 'Today' : 'Day ${day.dayNumber}',
            variant: TextVariant.labelXs,
            weight: TextWeight.bold,
            color: isToday ? TextColorToken.accent : TextColorToken.tertiary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.s2),
          Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.monetization_on, size: 28, color: coinColor),
              if (day.claimed)
                const Icon(Icons.check_circle,
                    size: 16, color: AppColors.feedbackSuccessIcon),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          AppText(
            formatThousands(day.amount),
            variant: TextVariant.labelSm,
            weight: TextWeight.bold,
            color: day.claimed
                ? TextColorToken.tertiary
                : TextColorToken.primary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXl,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          const Icon(Icons.event_busy,
              size: 28, color: AppColors.textTertiary),
          const SizedBox(height: AppSpacing.s3),
          AppText(
            title,
            variant: TextVariant.labelMd,
            weight: TextWeight.bold,
            align: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s1),
          AppText(
            body,
            variant: TextVariant.bodyXs,
            color: TextColorToken.secondary,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
