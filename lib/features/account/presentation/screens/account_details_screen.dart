// Port of src/pages/AccountDetails.tsx.
//
// Three SectionCards — Profile, Verified information, Address — with Discard /
// Save Changes inside the Profile card, and the warning banner in Verified
// information that points players at support for the fields they cannot edit.
//
// Reads from /user/me (already in AuthState) and writes with POST /updateProfile,
// whose payload is snake_case while the form is camelCase.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/utils/us_states.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_banner.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_toast.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/account_providers.dart';

class AccountDetailsScreen extends ConsumerStatefulWidget {
  const AccountDetailsScreen({super.key});

  @override
  ConsumerState<AccountDetailsScreen> createState() =>
      _AccountDetailsScreenState();
}

class _AccountDetailsScreenState
    extends ConsumerState<AccountDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _nickname = TextEditingController();
  final _phone = TextEditingController();
  final _line1 = TextEditingController();
  final _line2 = TextEditingController();
  final _city = TextEditingController();
  final _zip = TextEditingController();

  String? _state;
  String _email = '';
  String _dob = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  /// Identity fields sit flat under `data` on /user/me and under
  /// `identify_data` on /login, so read through both.
  void _prefill() {
    final profile = ref.read(authControllerProvider).profile;
    if (profile == null) return;

    final raw = profile.raw;
    final identity = raw['identify_data'];
    final id = identity is Map ? identity : const {};

    String pick(String key) {
      for (final source in [raw, id]) {
        final v = source[key];
        if (v is String && v.trim().isNotEmpty) return v;
      }
      return '';
    }

    _firstName.text = profile.firstName ?? pick('first_name');
    _lastName.text = pick('last_name');
    _nickname.text = profile.nickname ?? '';
    _phone.text = pick('phone');
    _line1.text = pick('line_1');
    _line2.text = pick('line_2');
    _city.text = pick('city');
    _zip.text = pick('zip');
    _email = profile.email ?? '';
    // birth_date arrives as an ISO timestamp; only the date part is shown.
    _dob = pick('birth_date').split('T').first;

    final province = pick('province');
    _state = kUsStates.any((s) => s.$1 == province) ? province : null;
  }

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _nickname,
      _phone,
      _line1,
      _line2,
      _city,
      _zip,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _goBack() => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.dashboard);

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      await ref.read(accountRepositoryProvider).updateProfile(
            firstName: _firstName.text,
            lastName: _lastName.text,
            nickname: _nickname.text,
            line1: _line1.text,
            line2: _line2.text,
            city: _city.text,
            province: _state ?? '',
            zip: _zip.text,
          );

      // Web invalidates ["/user/me"]; re-read so the side-panel greeting picks
      // up a changed nickname without a restart.
      await ref.read(authControllerProvider.notifier).refreshProfile();

      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Profile updated successfully',
        description: 'Your profile information has been updated.',
        variant: ToastVariant.success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Could not update profile',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundSurfaceRaised,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leadingWidth: 120,
        // Web shows an arrow plus a "Go Back" label, not a bare chevron.
        leading: TextButton.icon(
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back,
              size: 18, color: AppColors.textPrimary),
          label: const AppText(
            'Go Back',
            variant: TextVariant.labelMd,
            weight: TextWeight.bold,
          ),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
          ),
        ),
        title: const AppText(
          'Account Details',
          variant: TextVariant.headingH5,
          weight: TextWeight.bold,
        ),
        shape: const Border(
          bottom: BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              AppSpacing.s4,
              AppSpacing.s4,
              AppSpacing.s8,
            ),
            children: [
              // ── Profile ──
              _SectionCard(
                icon: Icons.person,
                title: 'Profile',
                subtitle:
                    'Change your nickname, full name and contact information.',
                children: [
                  AppTextField(
                    label: 'First name',
                    controller: _firstName,
                    required: true,
                    hintText: 'First name',
                    validator: (v) => Validators.required(v, 'First name'),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppTextField(
                    label: 'Last name',
                    controller: _lastName,
                    required: true,
                    hintText: 'Last name',
                    validator: (v) => Validators.required(v, 'Last name'),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppTextField(
                    label: 'Nickname',
                    controller: _nickname,
                    required: true,
                    hintText: 'Nickname',
                    hint: 'Visible to other players',
                    validator: (v) => Validators.required(v, 'Nickname'),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppTextField(
                    label: 'Phone number',
                    controller: _phone,
                    hintText: 'Phone number',
                    keyboardType: TextInputType.phone,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? null
                        : Validators.phoneNumber(v),
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  const Divider(color: AppColors.borderSubtle, height: 1),
                  const SizedBox(height: AppSpacing.s5),
                  // Web puts both actions inside the Profile card.
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Discard',
                          variant: AppButtonVariant.secondary,
                          fullWidth: true,
                          onPressed: _saving ? null : _goBack,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: AppButton(
                          label: 'Save Changes',
                          fullWidth: true,
                          loading: _saving,
                          onPressed: _saving ? null : _save,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // ── Verified information ──
              _SectionCard(
                icon: Icons.lock,
                title: 'Verified information',
                subtitle: 'These details are locked for account security.',
                children: [
                  _LockedField(
                    label: 'Email Address',
                    value: _email.isEmpty ? '—' : _email,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  _LockedField(
                    label: 'Date of birth',
                    value: _dob.isEmpty ? '—' : _dob,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppBanner(
                    title: 'Locked for security',
                    message: 'To change the DOB and email address, please '
                        'contact our support',
                    variant: BannerVariant.warning,
                    action: AppButton(
                      label: 'Contact Support',
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.xs,
                      onPressed: () =>
                          context.go('${AppRoutes.support}?form=open'),
                    ),
                  ),
                ],
              ),

              // ── Address ──
              _SectionCard(
                icon: Icons.location_on,
                title: 'Address',
                subtitle: 'Change your address details.',
                children: [
                  AppTextField(
                    label: 'Address Line 1',
                    controller: _line1,
                    hintText: 'Street address',
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppTextField(
                    label: 'Address Line 2',
                    controller: _line2,
                    optional: true,
                    hintText: 'Apartment, suite',
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppTextField(
                    label: 'City',
                    controller: _city,
                    hintText: 'City',
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  _StateSelect(
                    value: _state,
                    onChanged: (v) => setState(() => _state = v),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  AppTextField(
                    label: 'ZIP code',
                    controller: _zip,
                    hintText: 'ZIP',
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon + title + subtitle header over a bordered card, per SectionCard.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s4),
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXxl,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.backgroundBrandAlpha16,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: AppColors.textBrand),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      variant: TextVariant.labelLg,
                      weight: TextWeight.bold,
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      subtitle,
                      variant: TextVariant.bodyXs,
                      color: TextColorToken.secondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          ...children,
        ],
      ),
    );
  }
}

/// A disabled field with the lock adornment the web shows.
class _LockedField extends StatelessWidget {
  const _LockedField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          variant: TextVariant.labelMd,
          weight: TextWeight.semibold,
        ),
        const SizedBox(height: AppSpacing.s2),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.s4),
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
                  variant: TextVariant.bodyMd,
                  color: TextColorToken.secondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.lock, size: 14, color: AppColors.textTertiary),
            ],
          ),
        ),
      ],
    );
  }
}

/// FormSelect over US_STATES.
class _StateSelect extends StatelessWidget {
  const _StateSelect({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'State',
          variant: TextVariant.labelMd,
          weight: TextWeight.semibold,
        ),
        const SizedBox(height: AppSpacing.s2),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: AppColors.backgroundSurfaceRaised,
          style: AppText.styleFor(TextVariant.bodyMd),
          hint: const AppText(
            'Select state',
            variant: TextVariant.bodyMd,
            color: TextColorToken.tertiary,
          ),
          decoration: const InputDecoration(
            filled: true,
            fillColor: AppColors.backgroundSurfaceSunken,
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.s4,
              vertical: AppSpacing.s4,
            ),
            border: OutlineInputBorder(
              borderRadius: AppRadius.brXl,
              borderSide: BorderSide(color: AppColors.borderDefault),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.brXl,
              borderSide: BorderSide(color: AppColors.borderDefault),
            ),
          ),
          items: [
            for (final (code, name) in kUsStates)
              DropdownMenuItem(value: code, child: Text('$name ($code)')),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
