// Riverpod wiring — the counterpart of the web app's AuthProvider context plus
// the zustand auth store.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/storage/auth_store.dart';
import '../../../../core/storage/session_store.dart';
import '../../../../core/utils/device_info.dart';
import '../../../../core/utils/geolocation.dart';
import '../../data/auth_repository.dart';
import '../../data/models/auth_models.dart';

// ── Singletons ────────────────────────────────────────────────────────────────

final authStoreProvider = Provider<AuthStore>((ref) {
  final store = AuthStore();
  ref.onDispose(store.dispose);
  return store;
});

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(authStore: ref.watch(authStoreProvider));
  ref.onDispose(client.dispose);
  return client;
});

final deviceInfoProvider = Provider<DeviceInfoService>(
  (ref) => DeviceInfoService(),
);

final geolocationProvider = Provider<GeolocationService>(
  (ref) => GeolocationService(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    api: ref.watch(apiClientProvider),
    deviceInfo: ref.watch(deviceInfoProvider),
    geolocation: ref.watch(geolocationProvider),
  ),
);

// ── Session state ─────────────────────────────────────────────────────────────

enum AuthStatus { unknown, unauthenticated, authenticated }

@immutable
class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.profile,
    this.restrictionMessage,
  });

  final AuthStatus status;
  final UserProfile? profile;

  /// Set when a 403 restriction logged the player out mid-session; the login
  /// screen renders it as an inline banner, matching web.
  final String? restrictionMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? profile,
    String? restrictionMessage,
    bool clearRestriction = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        profile: profile ?? this.profile,
        restrictionMessage:
            clearRestriction ? null : restrictionMessage ?? this.restrictionMessage,
      );
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final store = ref.watch(authStoreProvider);

    // The API layer forces a logout on 401/403; reflect that in the UI so the
    // router redirects and the banner shows.
    final expiry = store.onSessionExpired.listen((_) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    });
    final restriction = store.onRestricted.listen((message) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        restrictionMessage: message,
      );
    });
    ref.onDispose(() {
      expiry.cancel();
      restriction.cancel();
    });

    return const AuthState();
  }

  /// Called once at startup — reads the persisted token so the router knows
  /// whether to open on /login or /dashboard.
  Future<void> restore() async {
    final store = ref.read(authStoreProvider);
    await store.load();
    if (!store.isAuthenticated) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }
    state = state.copyWith(status: AuthStatus.authenticated);
    // Best-effort: a stale token surfaces as a 401, which logs us back out.
    unawaited(_loadProfile());
  }

  Future<void> signIn(String token) async {
    await ref.read(authStoreProvider).setToken(token);
    state = state.copyWith(
      status: AuthStatus.authenticated,
      clearRestriction: true,
    );
    await _loadProfile();
  }

  Future<void> signOut() async {
    await ref.read(authStoreProvider).clear();
    ref.read(sessionStoreProvider).clear();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearRestriction() =>
      state = state.copyWith(clearRestriction: true);

  /// Re-reads /user/me. Called after Account Details saves so the side-panel
  /// greeting picks up a changed nickname without a restart — the web does the
  /// same with `queryClient.invalidateQueries(["/user/me"])`.
  Future<void> refreshProfile() => _loadProfile();

  Future<void> _loadProfile() async {
    try {
      final profile = await ref.read(authRepositoryProvider).me();
      state = state.copyWith(profile: profile);

      // Mirrors Login.tsx: first sign-in flips the onboarding flag server-side.
      if (profile.isFirstLogin) {
        await ref.read(authRepositoryProvider).completeOnboarding();
      }
    } catch (_) {
      // Non-fatal — the dashboard refetches on its own.
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
