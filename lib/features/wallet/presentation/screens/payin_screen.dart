// Port of src/pages/Payment/PayIn.tsx — /payin?amount=&gc=&sc=&description=
//
// Confirms what is being bought, then asks Breeze for a hosted checkout page
// and opens it in the in-app web view. The web sets window.location.href to
// the same URL.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../../shared/widgets/app_web_view.dart';
import '../../data/wallet_models.dart';
import '../../../lobby/presentation/providers/lobby_providers.dart';
import '../providers/wallet_providers.dart';

class PayInScreen extends ConsumerStatefulWidget {
  const PayInScreen({
    super.key,
    this.amount,
    this.gc,
    this.sc,
    this.description,
  });

  final String? amount;
  final String? gc;
  final String? sc;
  final String? description;

  @override
  ConsumerState<PayInScreen> createState() => _PayInScreenState();
}

class _PayInScreenState extends ConsumerState<PayInScreen> {
  String? _checkoutUrl;
  bool _busy = false;

  double get _amount => double.tryParse(widget.amount ?? '') ?? 0;

  Future<void> _startCheckout() async {
    if (_amount <= 0) return;
    setState(() => _busy = true);
    try {
      final url = await ref.read(redeemRepositoryProvider).createPayin(
            amount: _amount,
            description: widget.description ?? '',
          );
      if (!mounted) return;
      if (url == null) {
        AppToast.show(
          context,
          title: 'Checkout unavailable',
          description: 'No payment page was returned.',
          variant: ToastVariant.error,
        );
        return;
      }
      setState(() => _checkoutUrl = url);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Payment error',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Breeze bounces back to /order-complete or /order-aborted when it is done.
  void _watch(String url) {
    if (url.contains('order-complete')) {
      _finish(AppRoutes.orderComplete);
    } else if (url.contains('order-aborted')) {
      _finish(AppRoutes.orderComplete, aborted: true);
    }
  }

  void _finish(String route, {bool aborted = false}) {
    if (!mounted) return;
    // The balance changes on a completed purchase.
    ref.invalidate(walletBalanceProvider);
    setState(() => _checkoutUrl = null);
    context.go(aborted ? '$route?status=aborted' : route);
  }

  @override
  Widget build(BuildContext context) {
    if (_checkoutUrl != null) {
      return AppWebView(
        url: _checkoutUrl!,
        title: 'Checkout',
        subtitle: '\$${_amount.toStringAsFixed(2)}',
        onUrlChanged: _watch,
        onClose: () => setState(() => _checkoutUrl = null),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        title: const AppText(
          'Checkout',
          variant: TextVariant.headingH5,
          weight: TextWeight.bold,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.buyCoins),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            0,
            AppSpacing.s4,
            AppSpacing.s8,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s5),
              decoration: BoxDecoration(
                color: AppColors.backgroundSurface,
                borderRadius: AppRadius.brXxl,
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: Column(
                children: [
                  const AppText(
                    'You are buying',
                    variant: TextVariant.labelSm,
                    color: TextColorToken.secondary,
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  if ((widget.gc ?? '').isNotEmpty)
                    _Line(
                      icon: Icons.monetization_on,
                      color: AppColors.brandHappyGold,
                      text: 'GC ${formatThousands(
                        double.tryParse(widget.gc!) ?? 0,
                      )}',
                    ),
                  if ((widget.sc ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s2),
                    _Line(
                      icon: Icons.monetization_on,
                      color: AppColors.textBrand,
                      text: '+ SC ${widget.sc} free',
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s5),
                  const Divider(color: AppColors.borderSubtle, height: 1),
                  const SizedBox(height: AppSpacing.s4),
                  AppText(
                    '\$${_amount.toStringAsFixed(2)}',
                    variant: TextVariant.displayLg,
                    weight: TextWeight.bold,
                  ),
                  if ((widget.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s2),
                    AppText(
                      widget.description!,
                      variant: TextVariant.bodySm,
                      color: TextColorToken.secondary,
                      align: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: _amount <= 0 ? 'Nothing to pay for' : 'Continue to payment',
              fullWidth: true,
              loading: _busy,
              onPressed: (_amount <= 0 || _busy) ? null : _startCheckout,
            ),
            const SizedBox(height: AppSpacing.s4),
            const AppText(
              'Payments are handled on a secure page hosted by our payment '
              'provider. No card details are entered in the app.',
              variant: TextVariant.bodyXs,
              color: TextColorToken.tertiary,
              align: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AppSpacing.s2),
        Flexible(
          child: AppText(
            text,
            variant: TextVariant.headingH5,
            weight: TextWeight.bold,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
