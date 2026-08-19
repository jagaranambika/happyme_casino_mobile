// Redeem — Breeze cash payouts and the Prizeout gift-card session.

/// GET /breeze/customer/status — has the one-time payout profile been created?
class BreezeCustomerStatus {
  const BreezeCustomerStatus({required this.exists, required this.status});

  final bool exists;
  final String status;

  /// The web gates cash-out on exactly this pair.
  bool get isReady => exists && status == 'succeeded';

  static const BreezeCustomerStatus none =
      BreezeCustomerStatus(exists: false, status: '');

  factory BreezeCustomerStatus.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : const {};
    return BreezeCustomerStatus(
      exists: map['exists'] == true,
      status: map['status']?.toString() ?? '',
    );
  }
}

/// POST /breeze/payout → `{ data: { payoutPageUrl } }`, a hosted page the
/// player finishes the withdrawal on.
String? payoutPageUrlFrom(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is! Map) return null;
  final url = data['payoutPageUrl'];
  return url is String && url.isNotEmpty ? url : null;
}

/// POST /prizeout/session → an SDK session, not a URL. The gift-card widget is
/// a JavaScript SDK the web embeds, so mobile needs a WebView host to use it.
class PrizeoutSession {
  const PrizeoutSession({
    required this.sessionId,
    required this.partnerId,
    required this.env,
    required this.widgetSdkUrl,
  });

  final String sessionId;
  final String partnerId;
  final String env;
  final String widgetSdkUrl;

  factory PrizeoutSession.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : const {};
    return PrizeoutSession(
      sessionId: map['sessionId']?.toString() ?? '',
      partnerId: map['partnerId']?.toString() ?? '',
      env: map['env']?.toString() ?? '',
      widgetSdkUrl: map['widgetSdkUrl']?.toString() ?? '',
    );
  }
}

/// A withdrawal blocks new requests while it is still `created` or `pending`;
/// once approved (processing) or declined (canceled) another can be raised.
const kBlockingPayoutStatuses = {'pending', 'created'};

bool hasActivePayout(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is! List) return false;
  return data.whereType<Map>().any(
        (p) => kBlockingPayoutStatuses
            .contains(p['status']?.toString().toLowerCase()),
      );
}

/// Redeeming unlocks at this much redeemable SC.
const double kMinRedeemableSc = 100;
