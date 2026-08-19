// Port of src/pages/components/Support.tsx — the Help Center.
//
// The web renders three states from one route (`/support`, `/support/:topicId`,
// `/support/:topicId/:articleId`). Here each is its own screen so the platform
// back stack behaves, but the routes and content match.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../data/help_center.dart';
import '../widgets/help_article_body.dart';
import '../widgets/support_request_sheet.dart';

/// Popular searches, verbatim from the web.
const _popularSearches = [
  'How do I verify my account?',
  'Do Sweep coins Expire?',
  'How do I redeem prizes?',
  'Daily Bonus',
  'Bank account verification',
  'Transaction History',
];

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, this.openForm = false});

  /// `/support?form=open` jumps straight to Submit a Request, which is how the
  /// side panel's "Contact Us" and the self-exclusion banner link here.
  final bool openForm;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.openForm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showSupportRequestSheet(context);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Articles across every topic whose question matches the query.
  List<(HelpTopic, HelpArticle)> get _matches {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    return [
      for (final topic in kHelpTopics)
        for (final article in topic.allArticles)
          if (article.question.toLowerCase().contains(query)) (topic, article),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: const _SupportAppBar(title: 'Help Center'),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s8,
          ),
          children: [
            const AppText(
              'How can we help?',
              variant: TextVariant.headingH2,
              weight: TextWeight.bold,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s2),
            const AppText(
              'Find answers, ask questions, connect with our support team.',
              variant: TextVariant.bodyMd,
              color: TextColorToken.secondary,
              align: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s5),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              style: AppText.styleFor(TextVariant.bodyMd),
              decoration: InputDecoration(
                hintText: 'Search for answers',
                hintStyle: AppText.styleFor(
                  TextVariant.bodyMd,
                  color: TextColorToken.tertiary,
                ),
                prefixIcon: const Icon(Icons.search,
                    color: AppColors.textTertiary, size: 20),
                filled: true,
                fillColor: AppColors.backgroundSurface,
                border: const OutlineInputBorder(
                  borderRadius: AppRadius.brFull,
                  borderSide: BorderSide(color: AppColors.borderDefault),
                ),
                enabledBorder: const OutlineInputBorder(
                  borderRadius: AppRadius.brFull,
                  borderSide: BorderSide(color: AppColors.borderDefault),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s5),

            if (matches.isNotEmpty) ...[
              const AppText(
                'Results',
                variant: TextVariant.labelSm,
                color: TextColorToken.tertiary,
              ),
              const SizedBox(height: AppSpacing.s2),
              for (final (topic, article) in matches)
                _ArticleRow(
                  question: article.question,
                  sub: topic.title,
                  onTap: () => context.go(
                    '${AppRoutes.support}/${topic.id}/${article.id}',
                  ),
                ),
            ] else ...[
              const AppText(
                'Popular searches',
                variant: TextVariant.labelSm,
                color: TextColorToken.tertiary,
              ),
              const SizedBox(height: AppSpacing.s3),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  for (final tag in _popularSearches)
                    _Tag(
                      label: tag,
                      onTap: () {
                        _search.text = tag;
                        setState(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              const AppText(
                'All Topics',
                variant: TextVariant.headingH4,
                weight: TextWeight.bold,
              ),
              const SizedBox(height: AppSpacing.s4),
              for (final topic in kHelpTopics) ...[
                _TopicCard(
                  topic: topic,
                  onTap: () =>
                      context.go('${AppRoutes.support}/${topic.id}'),
                ),
                const SizedBox(height: AppSpacing.s3),
              ],
            ],

            const SizedBox(height: AppSpacing.s6),
            NeedMoreHelpCard(
              onSubmit: () => showSupportRequestSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// `/support/:topicId` — the topic's sections and their questions.
class SupportTopicScreen extends StatelessWidget {
  const SupportTopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context) {
    final topic = findTopic(topicId);
    if (topic == null) return const _NotFound();

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: _SupportAppBar(
        title: topic.title,
        onBack: () => context.go(AppRoutes.support),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s8,
          ),
          children: [
            Row(
              children: [
                _TopicIcon(icon: topic.icon),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        topic.title,
                        variant: TextVariant.headingH4,
                        weight: TextWeight.bold,
                      ),
                      AppText(
                        topic.sub,
                        variant: TextVariant.bodySm,
                        color: TextColorToken.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s6),
            for (final section in topic.sections) ...[
              AppText(
                section.title,
                variant: TextVariant.labelLg,
                weight: TextWeight.bold,
              ),
              const SizedBox(height: AppSpacing.s3),
              for (final article in section.articles)
                _ArticleRow(
                  question: article.question,
                  onTap: () => context.go(
                    '${AppRoutes.support}/${topic.id}/${article.id}',
                  ),
                ),
              const SizedBox(height: AppSpacing.s5),
            ],
            NeedMoreHelpCard(
              onSubmit: () => showSupportRequestSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// `/support/:topicId/:articleId` — one answer.
class SupportArticleScreen extends StatelessWidget {
  const SupportArticleScreen({
    super.key,
    required this.topicId,
    required this.articleId,
  });

  final String topicId;
  final String articleId;

  @override
  Widget build(BuildContext context) {
    final topic = findTopic(topicId);
    final article = findArticle(topic, articleId);
    if (topic == null || article == null) return const _NotFound();

    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: _SupportAppBar(
        title: topic.title,
        onBack: () => context.go('${AppRoutes.support}/${topic.id}'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s8,
          ),
          children: [
            AppText(
              article.question,
              variant: TextVariant.headingH4,
              weight: TextWeight.bold,
            ),
            const SizedBox(height: AppSpacing.s4),
            HelpArticleBody(blocks: article.body),
            const SizedBox(height: AppSpacing.s6),
            NeedMoreHelpCard(
              onSubmit: () => showSupportRequestSheet(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared pieces ─────────────────────────────────────────────────────────────

class _SupportAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _SupportAppBar({required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.backgroundCanvas,
      title: AppText(
        title,
        variant: TextVariant.headingH5,
        weight: TextWeight.bold,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: onBack ??
            () => context.canPop()
                ? context.pop()
                : context.go(AppRoutes.dashboard),
      ),
    );
  }
}

class _TopicIcon extends StatelessWidget {
  const _TopicIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.backgroundBrandAlpha16,
        borderRadius: AppRadius.brXl,
      ),
      child: Icon(icon, size: 22, color: AppColors.textBrand),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.topic, required this.onTap});

  final HelpTopic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSurface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brXl,
        side: BorderSide(color: AppColors.borderDefault),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            children: [
              _TopicIcon(icon: topic.icon),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      topic.title,
                      variant: TextVariant.labelMd,
                      weight: TextWeight.bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    AppText(
                      topic.sub,
                      variant: TextVariant.bodyXs,
                      color: TextColorToken.secondary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.textTertiary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({required this.question, required this.onTap, this.sub});

  final String question;
  final String? sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Material(
        color: AppColors.backgroundSurface,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brLg,
          side: BorderSide(color: AppColors.borderSubtle),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(question, variant: TextVariant.bodySm),
                      if (sub != null) ...[
                        const SizedBox(height: 2),
                        AppText(
                          sub!,
                          variant: TextVariant.bodyXs,
                          color: TextColorToken.tertiary,
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: AppColors.textTertiary, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSurfaceRaised,
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.borderDefault),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s2,
          ),
          child: AppText(
            label,
            variant: TextVariant.bodyXs,
            color: TextColorToken.secondary,
          ),
        ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCanvas,
      appBar: const _SupportAppBar(title: 'Help Center'),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppText(
                'That help article no longer exists.',
                variant: TextVariant.bodyMd,
                color: TextColorToken.secondary,
                align: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s4),
              TextButton(
                onPressed: () => context.go(AppRoutes.support),
                child: const AppText(
                  'Back to Help Center',
                  variant: TextVariant.labelMd,
                  color: TextColorToken.link,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
