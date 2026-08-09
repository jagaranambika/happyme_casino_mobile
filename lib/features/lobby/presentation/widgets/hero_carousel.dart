// Port of HeroCarousel + heroBanners. Both the marketing page and the signed-in
// lobby render this same block at the top, so it lives in one place.

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';

class HeroSlide {
  const HeroSlide({
    required this.title,
    required this.highlight,
    required this.description,
  });

  final String title;
  final String highlight;
  final String description;
}

/// The three `heroBanners` entries, verbatim.
const kHeroSlides = [
  HeroSlide(
    title: 'Start Playing with ',
    highlight: '250,000 GC + 5 SC',
    description:
        "New to HappyMe? Create your free account and we'll load you up with "
        'Gold Coins and Sweep Coins to kick things off.',
  ),
  HeroSlide(
    title: 'Claim Your ',
    highlight: 'Daily Rewards',
    description:
        'Come back every day to collect free Gold Coins and Sweep Coins.',
  ),
  HeroSlide(
    title: 'Hundreds of ',
    highlight: 'Exciting Games',
    description: 'Discover slots and table games with free daily rewards.',
  ),
];

class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    super.key,
    required this.claimLabel,
    required this.onClaim,
  });

  final String claimLabel;
  final VoidCallback onClaim;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 260,
          child: PageView.builder(
            controller: _controller,
            itemCount: kHeroSlides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => _HeroSlideCard(
              slide: kHeroSlides[i],
              claimLabel: widget.claimLabel,
              onClaim: widget.onClaim,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < kHeroSlides.length; i++)
              Container(
                width: i == _page ? 20 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color:
                      i == _page ? AppColors.textBrand : AppColors.borderDefault,
                  borderRadius: AppRadius.brFull,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeroSlideCard extends StatelessWidget {
  const _HeroSlideCard({
    required this.slide,
    required this.claimLabel,
    required this.onClaim,
  });

  final HeroSlide slide;
  final String claimLabel;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brXxl,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/why/hero-banners.png',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: AppColors.backgroundSurfaceRaised),
            ),
          ),
          // The art has no baked-in text; this scrim keeps the left side legible.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.backgroundCanvas.withValues(alpha: 0.95),
                    AppColors.backgroundCanvas.withValues(alpha: 0.45),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RichText(
                  text: TextSpan(
                    style: AppText.styleFor(
                      TextVariant.headingH4,
                      weight: TextWeight.bold,
                    ),
                    children: [
                      TextSpan(text: slide.title),
                      TextSpan(
                        text: slide.highlight,
                        style: TextStyle(
                          color: AppText.colorFor(TextColorToken.accent),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                AppText(
                  slide.description,
                  variant: TextVariant.bodySm,
                  color: TextColorToken.secondary,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.s4),
                AppButton(label: claimLabel, onPressed: onClaim),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
