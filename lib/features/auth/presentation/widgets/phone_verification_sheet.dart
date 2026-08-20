// Port of src/components/PhoneVerificationModal.tsx.
//
// Shown over whatever triggered the gate — a blocked game launch — so the
// player never loses their place. Completing it flips is_phone_verified
// server-side, and the caller retries.
//
// Two steps against the live routes: phone-verification/send-otp then
// /verify-otp.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../providers/auth_providers.dart';

/// Resolves true when the number was verified.
Future<bool> showPhoneVerificationSheet(
  BuildContext context, {
  String? phoneInitial,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (_) => _PhoneVerificationSheet(phoneInitial: phoneInitial),
  );
  return ok ?? false;
}

class _PhoneVerificationSheet extends ConsumerStatefulWidget {
  const _PhoneVerificationSheet({this.phoneInitial});

  final String? phoneInitial;

  @override
  ConsumerState<_PhoneVerificationSheet> createState() =>
      _PhoneVerificationSheetState();
}

class _PhoneVerificationSheetState
    extends ConsumerState<_PhoneVerificationSheet> {
  final _phoneKey = GlobalKey<FormState>();
  final _otpKey = GlobalKey<FormState>();
  late final _phone = TextEditingController(text: widget.phoneInitial ?? '');
  final _otp = TextEditingController();

  bool _sent = false;
  bool _busy = false;

  /// Resend cooldown, as the web modal runs.
  int _resendIn = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _resendIn = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _resendIn--);
      if (_resendIn <= 0) t.cancel();
    });
  }

  Future<void> _send() async {
    if (!(_phoneKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).sendPhoneOtp(_phone.text);
      if (!mounted) return;
      setState(() => _sent = true);
      _startCooldown();
      AppToast.show(
        context,
        title: 'Code sent',
        description: 'We texted a code to ${_phone.text.trim()}.',
        variant: ToastVariant.success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Could not send the code',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    if (!(_otpKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).verifyPhoneOtp(
            phoneNumber: _phone.text,
            otp: _otp.text,
          );
      // Pick up is_phone_verified so nothing asks again.
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Verification failed',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: AppText(
                      'Verify your phone',
                      variant: TextVariant.headingH4,
                      weight: TextWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s1),
              const AppText(
                'A verified mobile number is required before your first game.',
                variant: TextVariant.bodySm,
                color: TextColorToken.secondary,
              ),
              const SizedBox(height: AppSpacing.s5),
              Form(
                key: _phoneKey,
                child: AppTextField(
                  label: 'Phone Number',
                  controller: _phone,
                  hintText: '+1 201 555 0123',
                  required: true,
                  enabled: !_sent,
                  keyboardType: TextInputType.phone,
                  leadingIcon: Icons.phone_outlined,
                  validator: Validators.phoneNumber,
                  autofillHints: const [AutofillHints.telephoneNumber],
                ),
              ),
              if (_sent) ...[
                const SizedBox(height: AppSpacing.s4),
                Form(
                  key: _otpKey,
                  child: AppTextField(
                    label: 'Verification code',
                    controller: _otp,
                    hintText: '6-digit code',
                    required: true,
                    keyboardType: TextInputType.number,
                    leadingIcon: Icons.sms_outlined,
                    validator: Validators.otp,
                    onFieldSubmitted: (_) => _verify(),
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: _resendIn > 0
                        ? 'Resend in ${_resendIn}s'
                        : 'Send a new code',
                    variant: AppButtonVariant.link,
                    size: AppButtonSize.xs,
                    onPressed:
                        (_busy || _resendIn > 0) ? null : _send,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s5),
              AppButton(
                label: _sent
                    ? (_busy ? 'Verifying…' : 'Verify & Play')
                    : (_busy ? 'Sending…' : 'Send Code'),
                fullWidth: true,
                loading: _busy,
                onPressed: _busy ? null : (_sent ? _verify : _send),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
