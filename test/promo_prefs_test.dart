import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuwa_casino_app/features/promos/data/promo_prefs.dart';

Future<PromoPrefs> prefsWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return PromoPrefs(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('todayKey', () {
    test('formats as YYYY-MM-DD, matching the web slice', () {
      // `new Date().toISOString().slice(0, 10)` is UTC, so this is too.
      expect(PromoPrefs.todayKey(DateTime.utc(2026, 8, 16, 23, 59)),
          '2026-08-16');
      expect(PromoPrefs.todayKey(DateTime.utc(2026, 1, 5)), '2026-01-05');
    });
  });

  group('How to Play gate', () {
    test('is unvisited by default and sticks once marked', () async {
      final prefs = await prefsWith({});
      expect(prefs.visitedHowToPlay, isFalse);

      await prefs.markHowToPlayVisited();
      expect(prefs.visitedHowToPlay, isTrue);
    });

    test('reads the web key verbatim', () async {
      // A player migrating from web should not see it twice.
      final prefs = await prefsWith({'visitedHowToPlayModal': 'true'});
      expect(prefs.visitedHowToPlay, isTrue);
    });
  });

  group('once-a-day promo chain', () {
    test('runs when no date is stored, then not again that day', () async {
      final prefs = await prefsWith({});
      const today = '2026-08-16';

      expect(prefs.promosShownOn(today), isFalse);
      await prefs.markPromosShown(today);
      expect(prefs.promosShownOn(today), isTrue);
    });

    test('runs again the next day', () async {
      final prefs = await prefsWith({'promoModalsDate': '2026-08-15'});
      expect(prefs.promosShownOn('2026-08-16'), isFalse);
    });
  });

  group('reward extra offer', () {
    test('is offered only after a purchase and only once', () async {
      // No purchase yet → never offered.
      final fresh = await prefsWith({});
      expect(fresh.purchaseCompleted, isFalse);
      expect(fresh.rewardExtraPrompted, isFalse);

      // Purchased, not yet prompted → eligible.
      final eligible = await prefsWith({'hmc_purchase_completed': '1'});
      expect(eligible.purchaseCompleted, isTrue);
      expect(eligible.rewardExtraPrompted, isFalse);

      await eligible.markRewardExtraPrompted();
      expect(eligible.rewardExtraPrompted, isTrue);
    });
  });
}
