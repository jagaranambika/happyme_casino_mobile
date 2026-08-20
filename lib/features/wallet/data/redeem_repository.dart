// Redeem network calls.

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoints.dart';
import 'redeem_models.dart';

class RedeemRepository {
  const RedeemRepository(this._api);

  final ApiClient _api;

  /// Creates the one-time Breeze payout profile.
  Future<void> createCustomer() =>
      _api.post(Endpoints.breezeCustomer, body: const {});

  /// Requests a cash withdrawal. Returns the hosted page the player finishes
  /// on, or null when the backend declines to supply one.
  ///
  /// `redirect: false` matches the web — it takes the URL back and navigates
  /// itself rather than letting the API 302.
  Future<String?> createPayout(double amount) async {
    final json = await _api.post(
      Endpoints.breezePayout,
      body: {
        'amount': amount,
        'redirect': false,
        // The web attaches a SEON fraud session here; there is no SEON SDK on
        // mobile yet and the backend treats it as optional.
        'session': null,
      },
    );
    return payoutPageUrlFrom(json);
  }

  /// Breeze deposit. Returns the hosted checkout page for [amount] USD, or
  /// null when the backend accepted the deposit without one (the web then
  /// tells the player it is being processed).
  ///
  /// `description` is required by the API — the web carries the coin package
  /// description through, falling back to "Wallet top-up".
  ///
  /// `redirect: false` asks for JSON rather than a 302, which an XHR would
  /// follow cross-origin and get blocked on.
  Future<String?> createPayin({
    required double amount,
    String description = '',
  }) async {
    final json = await _api.post(
      Endpoints.breezePayin,
      body: {
        'amount': amount,
        'description':
            description.trim().isEmpty ? 'Wallet top-up' : description.trim(),
        'redirect': false,
        // The web attaches a SEON device-intelligence session; no SEON SDK on
        // mobile yet and the backend treats it as optional.
        'session': null,
      },
    );
    final data = json['data'];
    if (data is! Map) return null;
    for (final key in ['paymentPageUrl', 'redirectUrl']) {
      final v = data[key];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  }

  Future<PrizeoutSession> createPrizeoutSession() async =>
      PrizeoutSession.fromJson(
        await _api.post(Endpoints.prizeoutSession, body: const {}),
      );
}
