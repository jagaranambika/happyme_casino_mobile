// Lobby-side Riverpod wiring. Counterpart of the web app's
// user-profile-provider, minus the pieces the mobile lobby does not render.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/endpoints.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/coin_package.dart';
import '../../data/lobby_models.dart';
import '../../data/wallet_models.dart';

/// Gold / sweep balances for the signed-in header.
///
/// Deliberately forgiving: the lobby is browsable signed-out, and a balance
/// that fails to load must never blank the page. Any error resolves to zeroes,
/// exactly as the web header falls back to "0.00".
final walletBalanceProvider = FutureProvider<WalletBalance>((ref) async {
  final auth = ref.watch(authControllerProvider);
  if (!auth.isAuthenticated) return WalletBalance.zero;

  try {
    final api = ref.watch(apiClientProvider);
    return WalletBalance.fromJson(await api.get(Endpoints.walletBalance));
  } on ApiException {
    return WalletBalance.zero;
  }
});

/// Every game rail, from GET /lobby/dashboard.
///
/// The endpoint is open, so guests get the full catalogue too — only
/// `continuePlaying` needs a token. Watching auth status re-fetches on sign-in
/// so that rail appears without a restart, which is what the web app's
/// `params: { authed }` cache key achieves.
final lobbySectionsProvider = FutureProvider<LobbySections>((ref) async {
  ref.watch(authControllerProvider.select((s) => s.isAuthenticated));

  final api = ref.watch(apiClientProvider);
  return LobbySections.fromJson(await api.get(Endpoints.lobbyDashboard));
});

/// Coin packages for the Quick Buy strip. Open to guests like the rails, and
/// non-fatal: an empty list simply hides the section.
final quickBuyProvider = FutureProvider<List<CoinPackage>>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    return CoinPackage.listFrom(await api.get(Endpoints.quickBuy));
  } on ApiException {
    return const [];
  }
});
