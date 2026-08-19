// Port of src/pages/Redeem.tsx.
//
// Two ways out: cash via Breeze, and gift cards via Prizeout. Cash is wired end
// to end — POST /breeze/payout returns a hosted page the player finishes on,
// which opens in the browser here instead of `window.location.href`.
//
// Prizeout returns an SDK *session*, not a URL: the gift-card picker is a
// JavaScript widget the web embeds. That needs a WebView host on mobile, so the
// section says so rather than pretending to work.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/external_links.dart';
import '../../../../shared/widgets/app_banner.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../lobby/data/wallet_models.dart';
import '../../../lobby/presentation/providers/lobby_providers.dart';
import '../../data/redeem_models.dart';
import '../providers/wallet_providers.dart';

class RedeemScreen extends ConsumerStatefulWidget {
  const RedeemScreen({super.key, this.amount});

  /// `/redeem?amount=` prefills the field, as the web reads from the query.
  final String? amount;

  @override
  ConsumerState<RedeemScreen> createState() => _RedeemScreenState();
}

class _RedeemScreenState extends ConsumerState<RedeemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _cash = TextEditingController(
    text: (double.tryParse(widget.amount ?? '') ?? 0) > 0
        ? widget.amount!
        : '',
  );

  bool _busy = false;

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  Future<void> _cashOut() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.tryParse(_cash.text.trim()) ?? 0;

    setState(() => _busy = true);
    try {
      final repo = ref.read(redeemRepositoryProvider);

      // The payout profile is created once, on first cash-out.
      final customer = ref.read(breezeCustomerProvider).valueOrNull;
      if (customer == null || !customer.isReady) {
        await repo.createCustomer();
        ref.invalidate(breezeCustomerProvider);
      }

      final url = await repo.createPayout(amount);
      if (!mounted) return;

      if (url == null) {
        AppToast.show(
          context,
          title: 'Cashout error',
          description: 'No payout page was returned.',
          variant: ToastVariant.error,
        );
        return;
      }

      final opened = await ExternalLinks.open(Uri.parse(url));
      if (!mounted) return;
      if (opened) {
        // A fresh withdrawal blocks the next one until it is decided.
        ref.invalidate(activePayoutProvider);
      } else {
        AppToast.show(
          context,
          title: 'Could not open the payout page',
          description: 'No browser on this device could handle the link.',
          variant: ToastVariant.error,
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Cashout error',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _giftCards() async {
    setState(() => _busy = true);
    try {
      final session = await ref.read(redeemRepositoryProvider)
          .createPrizeoutSession();
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Gift cards need the Prizeout widget',
        description: 'Session ${session.sessionId.split('-').first}… created, '
            'but the picker is a web SDK that needs a WebView host.',
        variant: ToastVariant.info,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Could not start gift cards',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final balance =
        ref.watch(walletBalanceProvider).valueOrNull ?? WalletBalance.zero;
    final blocked = ref.watch(activePayoutProvider).valueOrNull ?? false;
    final redeemable = balance.withdrawableAmount;
    final canRedeem = redeemable >= kMinRedeemableSc;

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        title: const AppText(
          'Redeem',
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
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              0,
              AppSpacing.s4,
              AppSpacing.s8,
            ),
            children: [
              const AppText(
                'Cash out your Sweeps Coins as gift cards or cash.',
                variant: TextVariant.bodySm,
                color: TextColorToken.secondary,
              ),
              const SizedBox(height: AppSpacing.s5),

              _RedeemableCard(balance: balance),
              const SizedBox(height: AppSpacing.s5),

              if (blocked) ...[
                const AppBanner(
                  title: 'Withdrawal in progress',
                  message:
                      'You already have a withdrawal awaiting a decision. You '
                      'can request another once it is approved or declined.',
                  variant: BannerVariant.warning,
                ),
                const SizedBox(height: AppSpacing.s5),
              ],

              // ── Cash ──
              _Panel(
                title: 'Cash out',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Amount',
                      controller: _cash,
                      hintText: '0.00',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      hint: 'Up to SC ${redeemable.toStringAsFixed(2)}',
                      validator: (value) {
                        final v = double.tryParse((value ?? '').trim());
                        if (v == null || v <= 0) return 'Enter an amount';
                        if (v > redeemable) {
                          return 'More than your redeemable balance';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    AppButton(
                      label: canRedeem
                          ? 'Cash Out'
                          : 'Reach SC ${kMinRedeemableSc.toStringAsFixed(0)} '
                              'to cash out',
                      fullWidth: true,
                      loading: _busy,
                      onPressed:
                          (!canRedeem || blocked || _busy) ? null : _cashOut,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),

              // ── Gift cards ──
              _Panel(
                title: 'Gift cards',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'Swap Sweeps Coins for gift cards from hundreds of '
                      'brands, powered by Prizeout.',
                      variant: TextVariant.bodySm,
                      color: TextColorToken.secondary,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    AppButton(
                      label: 'Browse gift cards',
                      variant: AppButtonVariant.secondary,
                      fullWidth: true,
                      onPressed:
                          (!canRedeem || _busy) ? null : _giftCards,
                    ),
                  ],
                ),
              ),

              if (!canRedeem) ...[
                const SizedBox(height: AppSpacing.s5),
                AppBanner(
                  title: 'Not enough redeemable SC yet',
                  message: 'You need at least SC '
                      '${kMinRedeemableSc.toStringAsFixed(0)} in your '
                      'redeemable balance to cash out.',
                  variant: BannerVariant.info,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The teal "Redeemable to cash out" highlight.
class _RedeemableCard extends StatelessWidget {
  const _RedeemableCard({required this.balance});

  final WalletBalance balance;

  @override
  Widget build(BuildContext context) {
    final redeemable = balance.withdrawableAmount;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.textBrand.withValues(alpha: 0.10),
            AppColors.textBrand.withValues(alpha: 0.16),
          ],
        ),
        borderRadius: AppRadius.brLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: AppText(
                  'Redeemable to cash out',
                  variant: TextVariant.labelSm,
                  weight: TextWeight.semibold,
                  color: TextColorToken.brand,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: 4,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.feedbackSuccessIcon,
                  borderRadius: AppRadius.brFull,
                ),
                child: const AppText(
                  'WON FROM GAMES',
                  variant: TextVariant.labelXs,
                  weight: TextWeight.semibold,
                  color: TextColorToken.onBrand,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(Icons.monetization_on,
                  size: 30, color: AppColors.textBrand),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: AppText(
                  redeemable.toStringAsFixed(2),
                  variant: TextVariant.displayLg,
                  weight: TextWeight.bold,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: AppText(
                  '=\$${redeemable.toStringAsFixed(2)} max',
                  variant: TextVariant.labelSm,
                  color: TextColorToken.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          AppText(
            'Of your SC ${balance.sweep} total, only game-won coins can be '
            'cashed out. Redeeming unlocks once your redeemable balance '
            'reaches SC ${kMinRedeemableSc.toStringAsFixed(0)}.',
            variant: TextVariant.bodySm,
            color: TextColorToken.secondary,
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXxl,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            variant: TextVariant.labelLg,
            weight: TextWeight.bold,
          ),
          const SizedBox(height: AppSpacing.s4),
          child,
        ],
      ),
    );
  }
}
