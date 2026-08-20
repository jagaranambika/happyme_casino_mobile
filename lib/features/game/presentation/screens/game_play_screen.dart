// Port of src/pages/GamePlay.tsx — /play/:gameId.
//
// Asks the provider for a launch URL, then runs the game in the in-app web
// view. The web renders the same URL in an <iframe>.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_web_view.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../auth/presentation/widgets/phone_verification_sheet.dart';
import '../../data/game_launch.dart';

final gameLaunchRepositoryProvider = Provider<GameLaunchRepository>(
  (ref) => GameLaunchRepository(ref.watch(apiClientProvider)),
);

class GamePlayScreen extends ConsumerStatefulWidget {
  const GamePlayScreen({
    super.key,
    required this.gameId,
    this.provider,
    this.currency,
    this.name,
  });

  final String gameId;
  final String? provider;
  final String? currency;
  final String? name;

  @override
  ConsumerState<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends ConsumerState<GamePlayScreen> {
  String? _url;
  String? _error;
  bool _needsPhone = false;
  bool _loading = true;

  String get _currency => widget.currency == 'GC' ? 'GC' : 'SC';

  @override
  void initState() {
    super.initState();
    // Games are landscape-friendly; let the device rotate while playing and
    // restore portrait on the way out.
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    WidgetsBinding.instance.addPostFrameCallback((_) => _launch());
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Future<void> _launch() async {
    setState(() {
      _loading = true;
      _error = null;
      _needsPhone = false;
    });

    try {
      final url = await ref.read(gameLaunchRepositoryProvider).launch(
            provider: providerFrom(widget.provider),
            gameId: widget.gameId,
            currency: _currency,
          );
      if (!mounted) return;
      setState(() {
        _url = url;
        _loading = false;
        if (url == null) _error = 'Could not start the game. Please try again.';
      });
    } on PhoneVerificationRequired {
      // First-time gate. The web pops its PhoneVerificationModal over the game
      // and retries on success rather than sending the player elsewhere.
      if (!mounted) return;
      setState(() {
        _needsPhone = true;
        _loading = false;
      });

      final profile = ref.read(authControllerProvider).profile;
      final verified = await showPhoneVerificationSheet(
        context,
        phoneInitial: profile?.raw['phone'] as String?,
      );
      if (!mounted) return;
      if (verified) {
        setState(() => _needsPhone = false);
        await _launch();
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.name?.isNotEmpty == true ? widget.name! : 'Game';

    if (_url != null) {
      return AppWebView(
        url: _url!,
        title: title,
        subtitle: _currency,
        onClose: () => context.canPop()
            ? context.pop()
            : context.go(AppRoutes.dashboard),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCanvas,
        title: AppText(
          title,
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
      body: Center(
        child: _loading
            ? const CircularProgressIndicator(color: AppColors.textBrand)
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.s6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _needsPhone ? Icons.phone_android : Icons.error_outline,
                      size: 40,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    AppText(
                      _needsPhone
                          ? 'Verify your phone to play'
                          : 'Could not start the game',
                      variant: TextVariant.headingH5,
                      weight: TextWeight.bold,
                      align: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    AppText(
                      _needsPhone
                          ? 'A verified mobile number is required before your '
                              'first game.'
                          : _error ?? '',
                      variant: TextVariant.bodySm,
                      color: TextColorToken.secondary,
                      align: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s5),
                    if (_needsPhone)
                      AppButton(
                        label: 'Verify phone number',
                        onPressed: () async {
                          final profile =
                              ref.read(authControllerProvider).profile;
                          final ok = await showPhoneVerificationSheet(
                            context,
                            phoneInitial: profile?.raw['phone'] as String?,
                          );
                          if (ok && mounted) {
                            setState(() => _needsPhone = false);
                            await _launch();
                          }
                        },
                      )
                    else
                      AppButton(
                        label: 'Try again',
                        variant: AppButtonVariant.secondary,
                        onPressed: _launch,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
