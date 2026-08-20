// The in-app browser the hosted flows run in.
//
// Three things the web renders in an <iframe> or navigates to directly — game
// launch, Breeze checkout, and the Prizeout gift-card widget — are all hosted
// pages the backend hands us a URL for. On mobile they live here instead, so
// the player keeps the app chrome, the back button behaves, and we can watch
// the URL for the provider's completion redirects.

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import 'app_button.dart';
import 'app_text.dart';

class AppWebView extends StatefulWidget {
  const AppWebView({
    super.key,
    required this.url,
    required this.title,
    this.subtitle,
    this.onUrlChanged,
    this.onClose,
  });

  final String url;
  final String title;

  /// Shown beside the title — the play currency, or the amount being paid.
  final String? subtitle;

  /// Fires on every navigation so callers can detect the provider's
  /// success/abort redirects (e.g. /order-complete, /order-aborted).
  final ValueChanged<String>? onUrlChanged;

  final VoidCallback? onClose;

  @override
  State<AppWebView> createState() => _AppWebViewState();
}

class _AppWebViewState extends State<AppWebView> {
  late final WebViewController _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      // Games and hosted checkouts are JS-driven; without this they render blank.
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.backgroundCanvas)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            widget.onUrlChanged?.call(url);
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (e) {
            // Sub-resource failures are noise; only a failed main frame means
            // the page is actually broken.
            if (e.isForMainFrame != true) return;
            if (mounted) {
              setState(() {
                _error = e.description;
                _loading = false;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppText(
              widget.title,
              variant: TextVariant.labelMd,
              weight: TextWeight.bold,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (widget.subtitle != null)
              AppText(
                widget.subtitle!,
                variant: TextVariant.bodyXs,
                color: TextColorToken.brand,
              ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close',
          onPressed: widget.onClose ?? () => Navigator.of(context).maybePop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: () {
              setState(() => _error = null);
              _controller.reload();
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            if (_error == null) WebViewWidget(controller: _controller),
            if (_error != null) _Failed(message: _error!, onRetry: () {
              setState(() {
                _error = null;
                _loading = true;
              });
              _controller.reload();
            }),
            if (_loading && _error == null)
              const ColoredBox(
                color: AppColors.backgroundCanvas,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.textBrand),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 40, color: AppColors.textTertiary),
            const SizedBox(height: AppSpacing.s4),
            const AppText(
              'This page could not be loaded',
              variant: TextVariant.headingH5,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s3),
              decoration: BoxDecoration(
                color: AppColors.backgroundSurface,
                borderRadius: AppRadius.brXl,
                border: Border.all(color: AppColors.borderDefault),
              ),
              child: AppText(
                message,
                variant: TextVariant.bodyXs,
                color: TextColorToken.tertiary,
                align: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.s5),
            AppButton(
              label: 'Try again',
              variant: AppButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
