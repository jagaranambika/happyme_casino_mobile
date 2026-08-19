import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/features/wallet/data/daily_bonus.dart';
import 'package:zuwa_casino_app/features/wallet/data/wallet_models.dart';

void main() {
  group('CoinPackageFull', () {
    // Verbatim from GET /coin-packages — note the snake_case keys and the
    // string-typed decimals, unlike quick-buy's camelCase numbers.
    const raw = {
      'id': '0e8baf64-358f-41ec-bca1-64bdc9f3ffcf',
      'name': 'Special Discount',
      'gold_coins': 324000,
      'sweep_coins': '18.00',
      'price_usd': '11.99',
      'original_price_usd': '14.99',
      'bonus_percent': null,
      'badge_label': 'Special Discount',
      'is_featured': true,
      'sort_order': 1,
      'is_active': true,
    };

    test('parses string decimals and formats for display', () {
      final pkg = CoinPackageFull.fromJson(raw);

      expect(pkg.goldCoins, 324000);
      expect(pkg.goldFormatted, '324,000');
      expect(pkg.sweepFormatted, '18.00');
      expect(pkg.priceFormatted, r'$11.99');
      expect(pkg.originalPriceFormatted, r'$14.99');
      expect(pkg.onSale, isTrue);
      expect(pkg.isFeatured, isTrue);
    });

    test('hides the original price unless it is actually higher', () {
      final same = CoinPackageFull.fromJson({
        ...raw,
        'original_price_usd': '11.99',
      });
      expect(same.onSale, isFalse);
      expect(same.originalPriceFormatted, isNull);

      final none = CoinPackageFull.fromJson({
        ...raw,
        'original_price_usd': null,
      });
      expect(none.onSale, isFalse);
    });

    test('listFrom drops inactive packages and sorts by sort_order', () {
      final list = CoinPackageFull.listFrom({
        'data': [
          {...raw, 'id': 'c', 'sort_order': 3},
          {...raw, 'id': 'a', 'sort_order': 1},
          {...raw, 'id': 'gone', 'sort_order': 2, 'is_active': false},
        ],
      });

      expect(list.map((p) => p.id), ['a', 'c']);
    });
  });

  group('formatThousands', () {
    test('groups digits in threes', () {
      expect(formatThousands(0), '0');
      expect(formatThousands(999), '999');
      expect(formatThousands(1000), '1,000');
      expect(formatThousands(324000), '324,000');
      expect(formatThousands(1234567), '1,234,567');
    });
  });

  group('normalizeStatus', () {
    test('maps backend lifecycles onto the three badge states', () {
      for (final s in ['paid', 'PROCESSED', ' completed ', 'success']) {
        expect(normalizeStatus(s), HistoryStatus.completed, reason: s);
      }
      for (final s in ['failed', 'REJECTED', 'cancelled', 'refunded']) {
        expect(normalizeStatus(s), HistoryStatus.denied, reason: s);
      }
      // Pending is the catch-all, including unknown and null.
      for (final s in ['pending', 'processing', 'created', 'wat', null]) {
        expect(normalizeStatus(s), HistoryStatus.pending, reason: '$s');
      }
    });
  });

  group('history labels', () {
    test('currencyLabel maps the wallet currency types', () {
      expect(currencyLabel('SWEEP'), 'SC');
      expect(currencyLabel('gold'), 'GC');
      expect(currencyLabel('DIAMOND'), 'Diamonds');
      expect(currencyLabel('something-else'), '');
      expect(currencyLabel(null), '');
    });

    test('humanizeReference prefers the explicit label, else title-cases', () {
      expect(humanizeReference('DAILY_MISSION_CHECKIN'), 'Daily Sign-In Reward');
      expect(
        humanizeReference('REFERRAL_SIGNUP_BONUS'),
        'Referral Signup Bonus',
      );
      expect(humanizeReference(null), 'Bonus');
      expect(humanizeReference(''), 'Bonus');
    });
  });

  group('DailyBonusStatus', () {
    // Shape from DailyBonusResponse: status under `data`, calendar under
    // `config`.
    final json = {
      'data': {
        'isEligible': true,
        'currentDayNumber': 3,
        'bonusAmount': 5000,
        'alreadyClaimedToday': false,
      },
      'config': [
        {'dayNumber': 1, 'bonusAmount': 1000, 'bonusType': 'gold', 'claimed': true},
        {'dayNumber': 2, 'bonusAmount': 2000, 'bonusType': 'gold', 'claimed': true},
        {'dayNumber': 3, 'bonusAmount': 5000, 'bonusType': 'sweep', 'claimed': false},
        {'dayNumber': 4, 'bonusAmount': 9000, 'bonusType': 'sweep', 'claimed': true},
      ],
    };

    test('derives the three stat tiles the way the web does', () {
      final s = DailyBonusStatus.fromJson(json);

      expect(s.currentDayNumber, 3);
      expect(s.totalDays, 4);
      expect(s.claimedDays, 3);
      expect(s.remainingDays, 1);
      // GC Earned counts claimed *gold* only — the claimed sweep day (9000)
      // must not be added in.
      expect(s.goldEarned, 3000);
      expect(s.alreadyClaimedToday, isFalse);
    });

    test('empty status is safe to render', () {
      const s = DailyBonusStatus.empty;
      expect(s.claimedDays, 0);
      expect(s.totalDays, 0);
      expect(s.goldEarned, 0);
      expect(s.days, isEmpty);
    });

    test('tolerates a missing config array', () {
      final s = DailyBonusStatus.fromJson({'data': {'currentDayNumber': 1}});
      expect(s.days, isEmpty);
      expect(s.claimedDays, 0);
    });
  });
}
