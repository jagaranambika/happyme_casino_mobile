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

  Future<PrizeoutSession> createPrizeoutSession() async =>
      PrizeoutSession.fromJson(
        await _api.post(Endpoints.prizeoutSession, body: const {}),
      );
}
