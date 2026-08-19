import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/endpoints.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/promo_models.dart';
import '../../data/promo_prefs.dart';

/// Resolved once at startup so the popup chain can read flags synchronously.
final promoPrefsProvider = Provider<PromoPrefs>(
  (ref) => throw StateError('promoPrefsProvider must be overridden at boot'),
);

Future<PromoPrefs> loadPromoPrefs() async =>
    PromoPrefs(await SharedPreferences.getInstance());

final dailyMissionsProvider = FutureProvider<DailyMissions>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    return DailyMissions.fromJson(
      await api.get(Endpoints.dailyMissionStatus),
    );
  } on ApiException {
    // The popup still opens; it just shows the empty state.
    return DailyMissions.empty;
  }
});

final referralProfileProvider = FutureProvider<ReferralProfile>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    return ReferralProfile.fromJson(await api.get(Endpoints.referralProfile));
  } on ApiException {
    return ReferralProfile.empty;
  }
});

/// Raw payloads for the promos whose shapes the mobile popups only summarise.
final gcLoyaltyProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  try {
    return await ref.watch(apiClientProvider).get(Endpoints.gcLoyaltyStatus);
  } on ApiException {
    return const {};
  }
});

final subscriptionPlansProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final json =
        await ref.watch(apiClientProvider).get(Endpoints.subscriptionPlans);
    final data = json['data'];
    return data is List ? data.whereType<Map<String, dynamic>>().toList() : [];
  } on ApiException {
    return [];
  }
});

final rewardExtraPlansProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final json =
        await ref.watch(apiClientProvider).get(Endpoints.rewardExtraPlans);
    final data = json['data'];
    return data is List ? data.whereType<Map<String, dynamic>>().toList() : [];
  } on ApiException {
    return [];
  }
});
