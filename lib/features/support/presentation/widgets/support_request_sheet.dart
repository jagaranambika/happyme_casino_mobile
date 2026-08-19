// Port of SupportRequestModal.tsx as a bottom sheet.
//
// Reachable signed out on purpose: the self-exclusion banner and the side
// panel's "Contact Us" both route here, and a player locked out of their
// account is exactly who needs it.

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
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/support_providers.dart';

/// Issue types offered in the web select.
const _issueTypes = <String, String>{
  'account': 'Account & Profile',
  'payments': 'Payments & Purchases',
  'redemption': 'Prize Redemption',
  'games': 'Games & Technical Issues',
  'promotions': 'Promotions & Bonuses',
  'responsible': 'Responsible Gaming',
  'other': 'Something else',
};

Future<void> showSupportRequestSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
    ),
    builder: (_) => const _SupportRequestSheet(),
  );
}

class _SupportRequestSheet extends ConsumerStatefulWidget {
  const _SupportRequestSheet();

  @override
  ConsumerState<_SupportRequestSheet> createState() =>
      _SupportRequestSheetState();
}

class _SupportRequestSheetState extends ConsumerState<_SupportRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _description = TextEditingController();

  String? _issueType;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // Prefill from the signed-in profile, as the web modal does.
    final profile = ref.read(authControllerProvider).profile;
    _email.text = profile?.email ?? '';
    _firstName.text = profile?.firstName ?? '';
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      await ref.read(supportRepositoryProvider).submitRequest(
            firstName: _firstName.text,
            lastName: _lastName.text,
            email: _email.text,
            description: _description.text,
            issueType: _issueType ?? '',
            issueTypeLabel: _issueTypes[_issueType] ?? '',
            profile: ref.read(authControllerProvider).profile,
          );

      if (!mounted) return;
      Navigator.of(context).pop();
      AppToast.show(
        context,
        title: 'Request submitted',
        description: 'Our support team will get back to you soon.',
        variant: ToastVariant.success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(
        context,
        title: 'Could not submit',
        description: e.message,
        variant: ToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Lift above the keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (_, scrollController) => Form(
          key: _formKey,
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSpacing.s5),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: AppText(
                      'Submit a Request',
                      variant: TextVariant.headingH4,
                      weight: TextWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s1),
              const AppText(
                'Tell us what happened and our crew will pick it up.',
                variant: TextVariant.bodySm,
                color: TextColorToken.secondary,
              ),
              const SizedBox(height: AppSpacing.s5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'First Name',
                      controller: _firstName,
                      hintText: 'First name',
                      required: true,
                      validator: (v) => Validators.required(v, 'First name'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: AppTextField(
                      label: 'Last Name',
                      controller: _lastName,
                      hintText: 'Last name',
                      required: true,
                      validator: (v) => Validators.required(v, 'Last name'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                label: 'Email Address',
                controller: _email,
                hintText: 'Your email address',
                required: true,
                keyboardType: TextInputType.emailAddress,
                leadingIcon: Icons.mail_outline,
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.s4),
              const AppText(
                'Issue Type',
                variant: TextVariant.labelSm,
                weight: TextWeight.semibold,
              ),
              const SizedBox(height: AppSpacing.s2),
              DropdownButtonFormField<String>(
                initialValue: _issueType,
                dropdownColor: AppColors.backgroundSurfaceRaised,
                style: AppText.styleFor(TextVariant.bodyMd),
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: AppColors.backgroundSurfaceSunken,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: AppSpacing.s3,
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
                hint: const AppText(
                  'Choose a topic',
                  variant: TextVariant.bodyMd,
                  color: TextColorToken.tertiary,
                ),
                items: [
                  for (final entry in _issueTypes.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (v) => setState(() => _issueType = v),
              ),
              const SizedBox(height: AppSpacing.s4),
              AppTextField(
                label: 'Description',
                controller: _description,
                hintText: 'Tell us what went wrong',
                required: true,
                maxLines: 5,
                validator: (v) => Validators.required(v, 'Description'),
              ),
              const SizedBox(height: AppSpacing.s6),
              AppButton(
                label: _submitting ? 'Submitting…' : 'Submit Request',
                fullWidth: true,
                loading: _submitting,
                onPressed: _submitting ? null : _submit,
              ),
              const SizedBox(height: AppSpacing.s4),
            ],
          ),
        ),
      ),
    );
  }
}
