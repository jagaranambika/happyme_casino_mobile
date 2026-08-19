// Renders HelpBlock lists, including the `**bold**` spans the web article body
// uses.

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../data/help_center.dart';

/// Splits on `**…**` and emits alternating normal/bold spans.
List<TextSpan> boldSpans(String source, TextStyle base) {
  final spans = <TextSpan>[];
  final pattern = RegExp(r'\*\*(.+?)\*\*', dotAll: true);
  var index = 0;

  for (final match in pattern.allMatches(source)) {
    if (match.start > index) {
      spans.add(TextSpan(text: source.substring(index, match.start)));
    }
    spans.add(
      TextSpan(
        text: match.group(1),
        style: base.copyWith(fontWeight: FontWeight.w700),
      ),
    );
    index = match.end;
  }
  if (index < source.length) {
    spans.add(TextSpan(text: source.substring(index)));
  }
  return spans;
}

class HelpArticleBody extends StatelessWidget {
  const HelpArticleBody({super.key, required this.blocks});

  final List<HelpBlock> blocks;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = AppText.styleFor(
      TextVariant.bodyMd,
      color: TextColorToken.secondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in blocks) ...[
          switch (block.kind) {
            HelpBlockKind.heading => Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.s4,
                  bottom: AppSpacing.s2,
                ),
                child: AppText(
                  block.text,
                  variant: TextVariant.labelLg,
                  weight: TextWeight.bold,
                ),
              ),
            HelpBlockKind.paragraph => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                child: RichText(
                  text: TextSpan(
                    style: bodyStyle,
                    children: boldSpans(block.text, bodyStyle),
                  ),
                ),
              ),
            HelpBlockKind.bullets => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in block.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 7, right: 10),
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(
                                color: AppColors.textBrand,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: bodyStyle,
                                  children: boldSpans(item, bodyStyle),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          },
        ],
      ],
    );
  }
}

/// "Need More Help?" card, repeated at the foot of every Help Center view.
class NeedMoreHelpCard extends StatelessWidget {
  const NeedMoreHelpCard({super.key, required this.onSubmit});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: AppRadius.brXxl,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        children: [
          const AppText(
            'Need More Help?',
            variant: TextVariant.headingH5,
            weight: TextWeight.bold,
            align: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s2),
          const AppText(
            'Our customer support crew is available 24/7 for live support',
            variant: TextVariant.bodySm,
            color: TextColorToken.secondary,
            align: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s4),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.actionPrimaryDefault,
              foregroundColor: AppColors.textOnBrand,
              minimumSize: const Size(0, 44),
              shape: const StadiumBorder(),
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
            ),
            onPressed: onSubmit,
            child: Text(
              'Submit a Request',
              style: AppText.styleFor(
                TextVariant.labelMd,
                weight: TextWeight.bold,
              ).copyWith(color: AppColors.textOnBrand),
            ),
          ),
        ],
      ),
    );
  }
}
