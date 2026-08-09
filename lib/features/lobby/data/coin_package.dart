// GET /coin-packages/quick-buy — the lobby's Quick Buy strip.
// Mirrors the QuickBuyItem interface in Lobby.tsx (camelCase, numeric values).

class CoinPackage {
  const CoinPackage({
    required this.id,
    required this.name,
    required this.goldCoins,
    required this.freeSc,
    required this.priceUsd,
    required this.originalPriceUsd,
    required this.onSale,
    required this.badgeLabel,
    required this.isFeatured,
  });

  final String id;
  final String? name;
  final num goldCoins;
  final num freeSc;
  final num priceUsd;
  final num? originalPriceUsd;
  final bool onSale;
  final String? badgeLabel;
  final bool isFeatured;

  /// `fmtInt` in the web app — thousands separators, no decimals.
  String get goldFormatted => _thousands(goldCoins);

  String get priceFormatted => '\$${priceUsd.toStringAsFixed(2)}';

  String? get originalPriceFormatted {
    final original = originalPriceUsd;
    if (original == null || original <= priceUsd) return null;
    return '\$${original.toStringAsFixed(2)}';
  }

  factory CoinPackage.fromJson(Map<String, dynamic> json) => CoinPackage(
        id: json['id']?.toString() ?? '',
        name: json['name'] as String?,
        goldCoins: _num(json['goldCoins']),
        freeSc: _num(json['freeSc']),
        priceUsd: _num(json['priceUsd']),
        originalPriceUsd:
            json['originalPriceUsd'] == null ? null : _num(json['originalPriceUsd']),
        onSale: json['onSale'] == true,
        badgeLabel: json['badgeLabel'] as String?,
        isFeatured: json['isFeatured'] == true,
      );

  static List<CoinPackage> listFrom(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(CoinPackage.fromJson)
        .toList(growable: false);
  }

  static num _num(Object? raw) =>
      raw is num ? raw : num.tryParse(raw?.toString() ?? '') ?? 0;

  static String _thousands(num value) {
    final digits = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
