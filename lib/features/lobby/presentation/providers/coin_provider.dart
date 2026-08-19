// Port of src/store/coin.store.ts — the selected play currency, shared so the
// header switcher and the side-panel switcher never disagree.

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CoinKind { gold, sweep }

extension CoinKindX on CoinKind {
  /// Game-launch currency, as `coinToCurrency` maps it.
  String get currency => this == CoinKind.gold ? 'GC' : 'SC';

  String get label => this == CoinKind.gold ? 'Gold Coins' : 'Sweep Coins';
}

/// Defaults to gold, matching the web store's initial value.
final selectedCoinProvider =
    StateProvider<CoinKind>((ref) => CoinKind.gold);
