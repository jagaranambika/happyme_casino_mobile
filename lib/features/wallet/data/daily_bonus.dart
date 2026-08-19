// GET /bonus/status — the Daily Bonus tab's streak calendar.
// Shapes mirror DailyBonusResponse in components/modal/BuyCoins/DailyBonus.tsx.

enum BonusCoin { gold, sweep }

BonusCoin? _coin(Object? raw) => switch (raw?.toString().toLowerCase()) {
      'gold' => BonusCoin.gold,
      'sweep' => BonusCoin.sweep,
      _ => null,
    };

class DailyBonusDay {
  const DailyBonusDay({
    required this.dayNumber,
    required this.amount,
    required this.coin,
    required this.claimed,
  });

  final int dayNumber;
  final num amount;
  final BonusCoin coin;
  final bool claimed;

  factory DailyBonusDay.fromJson(Map<String, dynamic> json) => DailyBonusDay(
        dayNumber: _int(json['dayNumber']),
        amount: _num(json['bonusAmount']),
        coin: _coin(json['bonusType']) ?? BonusCoin.gold,
        claimed: json['claimed'] == true,
      );
}

class DailyBonusStatus {
  const DailyBonusStatus({
    required this.isEligible,
    required this.currentDayNumber,
    required this.bonusAmount,
    required this.alreadyClaimedToday,
    required this.days,
  });

  final bool isEligible;
  final int currentDayNumber;
  final num bonusAmount;
  final bool alreadyClaimedToday;

  /// The `config` array — one entry per day of the streak calendar.
  final List<DailyBonusDay> days;

  static const DailyBonusStatus empty = DailyBonusStatus(
    isEligible: false,
    currentDayNumber: 0,
    bonusAmount: 0,
    alreadyClaimedToday: false,
    days: [],
  );

  // The three stat tiles, computed exactly as the web does.
  int get claimedDays => days.where((d) => d.claimed).length;
  int get totalDays => days.length;
  int get remainingDays => totalDays - currentDayNumber;

  /// Gold only — sweep claims are not counted in "GC Earned".
  num get goldEarned => days
      .where((d) => d.claimed && d.coin == BonusCoin.gold)
      .fold<num>(0, (total, d) => total + d.amount);

  factory DailyBonusStatus.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final status = data is Map<String, dynamic> ? data : const {};
    final config = json['config'];

    return DailyBonusStatus(
      isEligible: status['isEligible'] == true,
      currentDayNumber: _int(status['currentDayNumber']),
      bonusAmount: _num(status['bonusAmount']),
      alreadyClaimedToday: status['alreadyClaimedToday'] == true,
      days: config is List
          ? config
              .whereType<Map<String, dynamic>>()
              .map(DailyBonusDay.fromJson)
              .toList()
          : const [],
    );
  }
}

num _num(Object? raw) =>
    raw is num ? raw : num.tryParse(raw?.toString() ?? '') ?? 0;

int _int(Object? raw) => _num(raw).toInt();
