// Section 7 of Dashboard.tsx — the marketing page's FAQ accordion.
//
// Web behaviour: exactly one panel open at a time, the first open on load, and
// tapping the open one closes it (`setOpenFaq(isOpen ? -1 : i)`). The chevron is
// a "+" that rotates 45° into an "×".

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text.dart';

class FaqEntry {
  const FaqEntry(this.question, this.answer);

  final String question;
  final String answer;
}

/// FAQ_ITEMS, verbatim.
const List<FaqEntry> kLobbyFaq = [
  FaqEntry(
    "What's the difference between GC and SC?",
    'Gold Coins (GC) are free virtual coins used purely for fun gameplay with '
        'no real-money value. Sweeps Coins (SC) are our promotional currency '
        'that can be redeemed for real prizes. You receive SC free with every '
        'GC purchase or via our daily bonuses — no purchase ever required to '
        'receive SC.',
  ),
  FaqEntry(
    'Can I win real money?',
    'Yes! Sweeps Coins (SC) can be redeemed for real prizes including cash. No '
        'purchase is necessary to receive Sweeps Coins or to participate in our '
        'sweepstakes promotions.',
  ),
  FaqEntry(
    'Is this legal in my state?',
    'HappyMe is available to players in 45+ US states. Our social casino model '
        'operates under sweepstakes law, which is legal in most states. We do '
        'not offer real-money gambling.',
  ),
  FaqEntry(
    'How do I redeem coins?',
    'Navigate to the Redeem page, select your prize, and submit your request. '
        'Most SC redemptions are processed within 3 business days via bank '
        'transfer or other available methods.',
  ),
];

class FaqAccordion extends StatefulWidget {
  const FaqAccordion({super.key, this.entries = kLobbyFaq});

  final List<FaqEntry> entries;

  @override
  State<FaqAccordion> createState() => _FaqAccordionState();
}

class _FaqAccordionState extends State<FaqAccordion> {
  /// Index of the open panel; -1 when all are closed.
  int _open = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < widget.entries.length; i++) ...[
          _FaqTile(
            entry: widget.entries[i],
            isOpen: _open == i,
            onTap: () => setState(() => _open = _open == i ? -1 : i),
          ),
          if (i != widget.entries.length - 1)
            const SizedBox(height: AppSpacing.s3),
        ],
      ],
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({
    required this.entry,
    required this.isOpen,
    required this.onTap,
  });

  final FaqEntry entry;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSurfaceRaised,
      borderRadius: AppRadius.brLg,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppText(
                      entry.question,
                      variant: TextVariant.labelLg,
                      weight: TextWeight.semibold,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  AnimatedRotation(
                    turns: isOpen ? 0.125 : 0, // 45°, "+" becomes "×"
                    duration: const Duration(milliseconds: 150),
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.backgroundSurfaceSunken,
                        shape: BoxShape.circle,
                      ),
                      child: const AppText(
                        '+',
                        variant: TextVariant.labelMd,
                        weight: TextWeight.bold,
                        color: TextColorToken.brand,
                      ),
                    ),
                  ),
                ],
              ),
              // Mounted only while open, mirroring `{isOpen && …}` — a closed
              // answer must not be reachable by screen readers or find().
              if (isOpen)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s3),
                  child: AppText(
                    entry.answer,
                    variant: TextVariant.bodySm,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
