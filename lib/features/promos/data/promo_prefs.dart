// The localStorage flags Lobby.tsx uses to sequence the promo popups.
//
// Non-sensitive display state, so SharedPreferences rather than the Keychain —
// the token store stays for credentials only.

import 'package:shared_preferences/shared_preferences.dart';

class PromoPrefs {
  const PromoPrefs(this._prefs);

  final SharedPreferences _prefs;

  // Keys are the web's, verbatim, so a future shared backend keeps meaning.
  static const _visitedHowToPlay = 'visitedHowToPlayModal';
  static const _promoModalsDate = 'promoModalsDate';
  static const _rewardExtraPrompted = 'hmc_reward_extra_prompted';
  static const _purchaseCompleted = 'hmc_purchase_completed';

  /// First-run only: How to Play leads, then hands off to Daily Missions.
  bool get visitedHowToPlay => _prefs.getString(_visitedHowToPlay) == 'true';
  Future<void> markHowToPlayVisited() =>
      _prefs.setString(_visitedHowToPlay, 'true');

  /// The Weekly → Invite → GC Loyalty chain runs at most once per calendar day.
  bool promosShownOn(String todayKey) =>
      _prefs.getString(_promoModalsDate) == todayKey;
  Future<void> markPromosShown(String todayKey) =>
      _prefs.setString(_promoModalsDate, todayKey);

  /// Reward Extra is offered once, after a purchase, and never auto-shown again.
  bool get purchaseCompleted => _prefs.getString(_purchaseCompleted) == '1';
  bool get rewardExtraPrompted => _prefs.getString(_rewardExtraPrompted) == '1';
  Future<void> markRewardExtraPrompted() =>
      _prefs.setString(_rewardExtraPrompted, '1');

  /// `YYYY-MM-DD`, matching `new Date().toISOString().slice(0, 10)`.
  static String todayKey([DateTime? now]) {
    final d = (now ?? DateTime.now()).toUtc();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}
