// Models for the Get Coins and Account History pages.

/// GET /coin-packages — snake_case, unlike the camelCase /coin-packages/quick-buy.
class CoinPackageFull {
  const CoinPackageFull({
    required this.id,
    required this.name,
    required this.goldCoins,
    required this.sweepCoins,
    required this.priceUsd,
    required this.originalPriceUsd,
    required this.bonusPercent,
    required this.badgeLabel,
    required this.isFeatured,
    required this.sortOrder,
  });

  final String id;
  final String? name;
  final num goldCoins;
  final num sweepCoins;
  final num priceUsd;
  final num? originalPriceUsd;
  final num? bonusPercent;
  final String? badgeLabel;
  final bool isFeatured;
  final int sortOrder;

  bool get onSale =>
      originalPriceUsd != null && originalPriceUsd! > priceUsd;

  String get goldFormatted => formatThousands(goldCoins);
  String get sweepFormatted => sweepCoins.toStringAsFixed(2);
  String get priceFormatted => '\$${priceUsd.toStringAsFixed(2)}';
  String? get originalPriceFormatted =>
      onSale ? '\$${originalPriceUsd!.toStringAsFixed(2)}' : null;

  factory CoinPackageFull.fromJson(Map<String, dynamic> json) =>
      CoinPackageFull(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String?,
        goldCoins: _num(json['gold_coins']),
        sweepCoins: _num(json['sweep_coins']),
        priceUsd: _num(json['price_usd']),
        originalPriceUsd: json['original_price_usd'] == null
            ? null
            : _num(json['original_price_usd']),
        bonusPercent: json['bonus_percent'] == null
            ? null
            : _num(json['bonus_percent']),
        badgeLabel: json['badge_label'] as String?,
        isFeatured: json['is_featured'] == true,
        sortOrder: _num(json['sort_order']).toInt(),
      );

  /// Active packages only, in the order the backend intends.
  static List<CoinPackageFull> listFrom(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];
    final out = data
        .whereType<Map<String, dynamic>>()
        .where((m) => m['is_active'] != false)
        .map(CoinPackageFull.fromJson)
        .toList();
    out.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return out;
  }
}

num _num(Object? raw) =>
    raw is num ? raw : num.tryParse(raw?.toString() ?? '') ?? 0;

/// Thousands separators, no decimals — the web's `fmtInt`.
String formatThousands(num value) {
  final digits = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

// ── Account history ───────────────────────────────────────────────────────────

/// The three states the badges render, per historyUtils.normalizeStatus.
enum HistoryStatus { completed, pending, denied }

HistoryStatus normalizeStatus(String? raw) {
  final s = (raw ?? '').toLowerCase().trim();
  const completed = {
    'paid',
    'processed',
    'completed',
    'succeeded',
    'success',
    'collected',
  };
  const denied = {
    'failed',
    'rejected',
    'aborted',
    'canceled',
    'cancelled',
    'expired',
    'denied',
    'refunded',
  };
  if (completed.contains(s)) return HistoryStatus.completed;
  if (denied.contains(s)) return HistoryStatus.denied;
  // pending, processing, created, and anything unknown
  return HistoryStatus.pending;
}

class HistoryRow {
  const HistoryRow({
    required this.id,
    required this.amountText,
    required this.status,
    this.subtitle,
    this.createdAt,
  });

  final String id;

  /// Already formatted — "$456.00" or "120 SC".
  final String amountText;
  final String? subtitle;
  final DateTime? createdAt;
  final HistoryStatus status;
}

/// GC / SC / Diamonds, per currencyLabel.
String currencyLabel(String? currencyType) {
  switch ((currencyType ?? '').toUpperCase()) {
    case 'SWEEP':
      return 'SC';
    case 'GOLD':
      return 'GC';
    case 'DIAMOND':
      return 'Diamonds';
    default:
      return '';
  }
}

const _referenceLabels = {
  'DAILY_MISSION_CHECKIN': 'Daily Sign-In Reward',
  'DAILY_MISSION_SPIN30': 'Daily Mission: Spin 30 Times',
  'DAILY_MISSION_SPIN100': 'Daily Mission: Spin 100 Times',
  'DAILY_MISSION_1GC': 'Daily Mission: Make 1 GC Purchase',
  'DAILY_MISSION_5GC': 'Daily Mission: Make 5 GC Purchases',
};

/// "REFERRAL_SIGNUP_BONUS" → "Referral Signup Bonus".
String humanizeReference(String? ref) {
  if (ref == null || ref.isEmpty) return 'Bonus';
  final mapped = _referenceLabels[ref];
  if (mapped != null) return mapped;
  return ref
      .toLowerCase()
      .split('_')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

/// reference_type values the Bonus tab asks for.
const kBonusReferenceTypes = [
  'DAILY_BONUS',
  'SIGNUP_BONUS',
  'REFERRAL_SIGNUP_BONUS',
  'REFERRAL_MILESTONE_REWARD',
  'REWARD_EXTRA_ACTIVATION_BONUS',
  'REWARD_EXTRA_BONUS',
  'GC_LOYALTY_REWARD',
  'DAILY_MISSION_CHECKIN',
  'DAILY_MISSION_SPIN30',
  'DAILY_MISSION_SPIN100',
  'DAILY_MISSION_1GC',
];
