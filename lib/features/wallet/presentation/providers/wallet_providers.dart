import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/endpoints.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/daily_bonus.dart';
import '../../data/redeem_models.dart';
import '../../data/redeem_repository.dart';
import '../../data/wallet_models.dart';

/// GET /coin-packages — the full catalogue behind Get Coins.
final coinPackagesProvider = FutureProvider<List<CoinPackageFull>>((ref) async {
  final api = ref.watch(apiClientProvider);
  return CoinPackageFull.listFrom(await api.get(Endpoints.coinPackages));
});

/// Which Account History tab to load.
enum HistoryTab { purchase, redemption, bonus }

extension HistoryTabX on HistoryTab {
  String get label => switch (this) {
        HistoryTab.purchase => 'Purchase',
        HistoryTab.redemption => 'Redemption',
        HistoryTab.bonus => 'Bonus',
      };

  /// Matches the `/account-history/:tab` segment the web uses.
  String get slug => name;

  String get emptyText => switch (this) {
        HistoryTab.purchase => 'No deposits yet.',
        HistoryTab.redemption => 'No redemptions yet.',
        HistoryTab.bonus => 'No bonuses yet.',
      };
}

/// Rows for one tab. Each tab hits a different endpoint and maps its own
/// payload into the shared HistoryRow shape, exactly as the three web
/// components do.
final historyProvider =
    FutureProvider.family<List<HistoryRow>, HistoryTab>((ref, tab) async {
  final api = ref.watch(apiClientProvider);

  DateTime? parseDate(Object? raw) =>
      raw == null ? null : DateTime.tryParse(raw.toString())?.toLocal();

  switch (tab) {
    case HistoryTab.purchase:
    case HistoryTab.redemption:
      final path = tab == HistoryTab.purchase
          ? Endpoints.payins
          : Endpoints.payouts;
      final json = await api.get(path, query: {'limit': 50});
      final data = json['data'];
      if (data is! List) return const [];
      return data.whereType<Map<String, dynamic>>().map((item) {
        final amount = _num(item['amount']);
        return HistoryRow(
          id: item['id']?.toString() ?? '',
          amountText: '\$${amount.toStringAsFixed(2)}',
          subtitle: item['description'] as String?,
          createdAt: parseDate(item['createdAt']),
          status: normalizeStatus(item['status'] as String?),
        );
      }).toList();

    case HistoryTab.bonus:
      final json = await api.get(
        Endpoints.walletTransactions,
        query: {
          'reference_type': kBonusReferenceTypes.join(','),
          'transaction_type': 'CREDIT',
          'limit': 50,
        },
      );
      final data = json['data'];
      if (data is! List) return const [];
      return data.whereType<Map<String, dynamic>>().map((item) {
        // `amount` is an integer column and truncates fractions, so prefer
        // amount_exact when the backend supplies it (SC is fractional).
        final exact = item['amount_exact'];
        final amount = exact != null ? _num(exact) : _num(item['amount']);
        final label = currencyLabel(item['currency_type'] as String?);
        return HistoryRow(
          id: item['id']?.toString() ?? '',
          amountText: '$amount $label'.trim(),
          subtitle: humanizeReference(item['reference_type'] as String?),
          createdAt: parseDate(item['createdAt'] ?? item['created_at']),
          status: normalizeStatus(item['status'] as String? ?? 'completed'),
        );
      }).toList();
  }
});

num _num(Object? raw) =>
    raw is num ? raw : num.tryParse(raw?.toString() ?? '') ?? 0;

/// Daily Bonus streak.
///
/// `/bonus/status` is not deployed on dev — it 404s — so a missing route
/// resolves to null and the tab renders an explicit "not available yet" state
/// rather than an error or an empty calendar. The moment the backend ships it,
/// this starts returning data with no further change here.
final dailyBonusProvider = FutureProvider<DailyBonusStatus?>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    return DailyBonusStatus.fromJson(await api.get(Endpoints.bonusStatus));
  } on ApiException catch (e) {
    if (e.isMissingEndpoint) return null;
    rethrow;
  }
});

/// Claims today's reward. Returns false when the route is missing.
final claimDailyBonusProvider = Provider<Future<bool> Function()>((ref) {
  return () async {
    try {
      await ref.read(apiClientProvider).post(Endpoints.bonusClaim, body: const {});
      ref.invalidate(dailyBonusProvider);
      return true;
    } on ApiException catch (e) {
      if (e.isMissingEndpoint) return false;
      rethrow;
    }
  };
});

// ── Redeem ────────────────────────────────────────────────────────────────────

/// GET /breeze/customer/status — the one-time payout profile.
final breezeCustomerProvider =
    FutureProvider<BreezeCustomerStatus>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    return BreezeCustomerStatus.fromJson(
      await api.get(Endpoints.breezeCustomerStatus),
    );
  } on ApiException {
    // Web passes retry:false and treats a failure as "not set up yet".
    return BreezeCustomerStatus.none;
  }
});

/// True while a withdrawal is still created/pending — blocks a new request.
final activePayoutProvider = FutureProvider<bool>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    return hasActivePayout(await api.get(Endpoints.payouts));
  } on ApiException {
    return false;
  }
});

final redeemRepositoryProvider = Provider<RedeemRepository>(
  (ref) => RedeemRepository(ref.watch(apiClientProvider)),
);
