import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/features/support/data/help_center.dart';
import 'package:zuwa_casino_app/features/support/presentation/widgets/help_article_body.dart';

void main() {
  group('help centre data', () {
    test('carries every topic from the web module', () {
      expect(kHelpTopics.map((t) => t.id), [
        'account-profile',
        'payments-purchases',
        'prize-redemption',
        'games-technical',
        'promotions-bonuses',
        'responsible-gaming',
      ]);
    });

    test('every article has an id, a question and a body', () {
      for (final topic in kHelpTopics) {
        expect(topic.sections, isNotEmpty, reason: topic.id);
        for (final article in topic.allArticles) {
          expect(article.id, isNotEmpty);
          expect(article.question, isNotEmpty);
          expect(article.body, isNotEmpty, reason: article.id);
        }
      }
    });

    test('article ids are unique inside a topic', () {
      for (final topic in kHelpTopics) {
        final ids = topic.allArticles.map((a) => a.id).toList();
        expect(ids.toSet().length, ids.length, reason: topic.id);
      }
    });

    test('findTopic / findArticle resolve the deep-link segments', () {
      final topic = findTopic('account-profile');
      expect(topic, isNotNull);
      expect(findArticle(topic, 'update-account-details'), isNotNull);

      // Bad segments resolve to null rather than throwing, so the screen can
      // show its not-found state.
      expect(findTopic('nope'), isNull);
      expect(findArticle(topic, 'nope'), isNull);
      expect(findArticle(null, 'update-account-details'), isNull);
    });
  });

  group('boldSpans', () {
    const style = TextStyle(fontWeight: FontWeight.w400);

    test('splits **bold** runs out of the surrounding text', () {
      final spans = boldSpans('Update your **home address** today.', style);

      expect(spans.map((s) => s.text).toList(), [
        'Update your ',
        'home address',
        ' today.',
      ]);
      expect(spans[1].style?.fontWeight, FontWeight.w700);
      expect(spans[0].style?.fontWeight, isNull); // inherits the base
    });

    test('handles several runs and text with no markup', () {
      expect(boldSpans('**a** and **b**', style).length, 3);
      expect(boldSpans('plain', style).single.text, 'plain');
    });

    test('leaves a lone asterisk pair alone', () {
      // Guards against the regex eating an unclosed marker.
      expect(boldSpans('2 ** 3 is not bold', style).single.text,
          '2 ** 3 is not bold');
    });
  });
}
