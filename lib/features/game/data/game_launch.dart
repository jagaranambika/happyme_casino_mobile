// Game launch — POST to the provider's endpoint, get a hosted URL back.
//
// Mirrors GamePlay.tsx: revolver and vegas take different payload shapes and
// return the URL at a different depth, so each provider maps its own.

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/endpoints.dart';

enum GameProvider { revolver, vegas }

GameProvider providerFrom(String? raw) =>
    (raw ?? '').toLowerCase() == 'vegas' ? GameProvider.vegas : GameProvider.revolver;

/// Raised when the backend wants a verified phone number before play.
/// The web shows its PhoneVerificationModal and retries on success.
class PhoneVerificationRequired implements Exception {
  const PhoneVerificationRequired();
}

class GameLaunchRepository {
  const GameLaunchRepository(this._api);

  final ApiClient _api;

  /// Returns the launch URL, or throws [PhoneVerificationRequired].
  ///
  /// [currency] is 'GC' or 'SC'; [variant] is 'mobile' here, where the web
  /// picks by viewport width.
  Future<String?> launch({
    required GameProvider provider,
    required String gameId,
    required String currency,
    String variant = 'mobile',
  }) async {
    try {
      if (provider == GameProvider.vegas) {
        final json = await _api.post(Endpoints.vegasLaunch, body: {
          'game_config_id': gameId,
          // vegasAmountType(): GC → goldcoins, otherwise sweepcoins.
          'amount_type': currency == 'GC' ? 'goldcoins' : 'sweepcoins',
          'platform': variant,
          'language': 'en',
          // The web attaches a SEON fraud session; no SEON SDK on mobile yet
          // and the backend treats it as optional.
          'session': null,
        });
        final url = json['launchUrl'];
        return url is String && url.isNotEmpty ? url : null;
      }

      final json = await _api.post(Endpoints.revolverLaunch, body: {
        'gameId': gameId,
        'currency': currency,
        'variant': variant,
        'redirect': true,
        'session': null,
      });
      // Revolver nests it one level deeper than vegas does.
      final data = json['data'];
      final url = data is Map ? data['url'] : null;
      return url is String && url.isNotEmpty ? url : null;
    } on ApiException catch (e) {
      if (e.data?['code'] == 'PHONE_VERIFICATION_REQUIRED') {
        throw const PhoneVerificationRequired();
      }
      rethrow;
    }
  }
}
