// Port of PromotionsRail.tsx.
//
// Web pins two collapsible rails to the left and right edges of a wide desktop
// canvas. A phone has no spare edge — a fixed rail would either cover content
// or shrink it — so the six items become one horizontally scrolling strip under
// the hero. Same icon-over-uppercase-label chips, same on-demand opening, and
// every item stays reachable with a thumb.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text.dart';
import '../promo_chain.dart';

class _RailItem {
  const _RailItem({
    required this.label,
    required this.icon,
    this.promo,
    this.route,
  });

  final String label;
  final IconData icon;

  /// Opens a popup…
  final PromoKind? promo;

  /// …or navigates, for the items the web links rather than modals.
  final String? route;
}

/// Left rail then right rail, in the web's order.
const _items = [
  _RailItem(
    label: 'INVITE\nFRIEND',
    icon: Icons.group_add,
    promo: PromoKind.invite,
  ),
  _RailItem(
    label: 'REWARD\nEXTRA',
    icon: Icons.auto_awesome,
    promo: PromoKind.rewardExtra,
  ),
  _RailItem(
    label: 'REQUEST\nPOSTAL CODE',
    icon: Icons.mail_outline,
    route: AppRoutes.requestPostalCode,
  ),
  _RailItem(
    label: 'GC LOYALTY\nBONUS',
    icon: Icons.workspace_premium,
    promo: PromoKind.gcLoyalty,
  ),
  _RailItem(
    label: 'WEEKLY\nSUBSCRIPTION',
    icon: Icons.calendar_month,
    promo: PromoKind.weekly,
  ),
  _RailItem(
    label: 'DAILY\nMISSION',
    icon: Icons.military_tech,
    promo: PromoKind.dailyMissions,
  ),
];

class PromotionsRail extends ConsumerWidget {
  const PromotionsRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppText(
          'Promotions',
          variant: TextVariant.labelSm,
          color: TextColorToken.tertiary,
        ),
        const SizedBox(height: AppSpacing.s2),
        SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: _items.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.s3),
            itemBuilder: (_, i) => _Chip(
              item: _items[i],
              onTap: () {
                final item = _items[i];
                if (item.route != null) {
                  context.go(item.route!);
                } else if (item.promo != null) {
                  openPromo(context, ref, item.promo!);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.item, required this.onTap});

  final _RailItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      child: Material(
        color: AppColors.backgroundSurface,
        clipBehavior: Clip.antiAlias,
        // The web rail is outlined in the accent gold; keep that cue.
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brXl,
          side: BorderSide(color: AppColors.textAccent),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s2,
              vertical: AppSpacing.s3,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, size: 28, color: AppColors.textAccent),
                const SizedBox(height: AppSpacing.s2),
                AppText(
                  item.label,
                  variant: TextVariant.labelXs,
                  weight: TextWeight.bold,
                  align: TextAlign.center,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
