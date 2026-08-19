// Port of src/pages/AccountHistory/* — routed at /account-history[/:tab].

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

class AccountHistoryScreen extends ConsumerWidget {
  const AccountHistoryScreen({super.key, this.tab});

  /// `/account-history/:tab`; anything unrecognised falls back to Purchase,
  /// as the web does.
  final String? tab;

  HistoryTab get _active => HistoryTab.values.firstWhere(
        (t) => t.slug == tab,
        orElse: () => HistoryTab.purchase,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = _active;
    final async = ref.watch(historyProvider(active));

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        title: const AppText(
          'Account History',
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
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.backgroundSurfaceRaised,
                  borderRadius: AppRadius.brFull,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    for (final t in HistoryTab.values)
                      Expanded(
                        child: _TabPill(
                          label: t.label,
                          selected: t == active,
                          onTap: () => context
                              .go('${AppRoutes.accountHistory}/${t.slug}'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.textBrand),
                ),
                error: (_, __) => _Empty(
                  icon: Icons.cloud_off,
                  title: 'History could not be loaded',
                  body: 'Pull down to try again.',
                  onRetry: () => ref.invalidate(historyProvider(active)),
                ),
                data: (rows) {
                  if (rows.isEmpty) {
                    return _Empty(
                      icon: Icons.receipt_long_outlined,
                      title: active.emptyText,
                      body: 'Anything you do will show up here.',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.refresh(historyProvider(active).future),
                    color: AppColors.textBrand,
                    backgroundColor: AppColors.backgroundSurface,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s4,
                        0,
                        AppSpacing.s4,
                        AppSpacing.s8,
                      ),
                      itemCount: rows.length,
                      separatorBuilder: (_, __) => const Divider(
                        color: AppColors.borderSubtle,
                        height: 1,
                      ),
                      itemBuilder: (_, i) => _Row(row: rows[i]),
                    ),
                  );
                },
              ),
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
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
          child: AppText(
            label,
            variant: TextVariant.labelMd,
            weight: TextWeight.bold,
            align: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            color:
                selected ? TextColorToken.onBrand : TextColorToken.secondary,
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final HistoryRow row;

  /// "2026-08-14" / "11:42am", matching formatTimestamp.
  (String, String) get _stamp {
    final at = row.createdAt;
    if (at == null) return ('—', '');
    final date = '${at.year.toString().padLeft(4, '0')}-'
        '${at.month.toString().padLeft(2, '0')}-'
        '${at.day.toString().padLeft(2, '0')}';
    final hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final time = '$hour12:${at.minute.toString().padLeft(2, '0')}'
        '${at.hour < 12 ? 'am' : 'pm'}';
    return (date, time);
  }

  @override
  Widget build(BuildContext context) {
    final (date, time) = _stamp;
    final sub = [
      if (row.subtitle != null && row.subtitle!.isNotEmpty) row.subtitle!,
      if (time.isEmpty) date else '$date | $time',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppText('Amount', variant: TextVariant.bodyMd),
                    const SizedBox(width: AppSpacing.s2),
                    Flexible(
                      child: AppText(
                        row.amountText,
                        variant: TextVariant.bodyMd,
                        weight: TextWeight.bold,
                        color: TextColorToken.accent,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s1),
                AppText(
                  sub,
                  variant: TextVariant.bodyXs,
                  color: TextColorToken.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          _StatusBadge(status: row.status),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final HistoryStatus status;

  @override
  Widget build(BuildContext context) {
    // Figma: PENDING=warning, COMPLETED=success, DENIED=error.
    final (background, label) = switch (status) {
      HistoryStatus.completed => (AppColors.feedbackSuccessIcon, 'COMPLETED'),
      HistoryStatus.pending => (AppColors.feedbackWarningIcon, 'PENDING'),
      HistoryStatus.denied => (AppColors.feedbackErrorIcon, 'DENIED'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.brFull,
      ),
      child: AppText(
        label,
        variant: TextVariant.labelXs,
        weight: TextWeight.bold,
        color: TextColorToken.onBrand,
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({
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
