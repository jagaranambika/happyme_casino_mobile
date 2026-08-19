// Shape of GET /wallet-balance, the header's gold/sweep figures.
// Mirrors WalletBalanceResponse["data"] in src/types/wallet.ts.

class WalletBalance {
  const WalletBalance({
    required this.gold,
    required this.sweep,
    this.withdrawable = '0.00',
  });

  /// Already formatted for display — the web app renders these strings
  /// straight into the header rather than re-formatting numbers.
  final String gold;
  final String sweep;

  /// `withdrawable_balance` — the game-won slice of SC that Redeem can cash
  /// out. Always ≤ sweep.
  final String withdrawable;

  double get withdrawableAmount => double.tryParse(withdrawable) ?? 0;

  static const WalletBalance zero = WalletBalance(gold: '0.00', sweep: '0.00');

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : json;
    return WalletBalance(
      gold: _amount(map['gold'] ?? map['gc'] ?? map['gold_coins']),
      sweep: _amount(map['sweep'] ?? map['sc'] ?? map['sweep_coins']),
      withdrawable: _amount(map['withdrawable_balance'] ?? 0),
    );
  }

  /// The backend has answered with both strings and numbers for these across
  /// builds, so normalise rather than assuming either.
  static String _amount(Object? raw) {
    if (raw == null) return '0.00';
    if (raw is num) return raw.toStringAsFixed(2);
    final parsed = num.tryParse(raw.toString());
    return parsed?.toStringAsFixed(2) ?? raw.toString();
  }
}
