// Mirrors src/store/auth.store.ts.
//
// The web app keeps the JWT in localStorage; on mobile the token is stored in
// the iOS Keychain / Android EncryptedSharedPreferences instead, because a
// bearer token on a rooted device is otherwise readable by any app.

import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStore {
  AuthStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  static const _tokenKey = 'happyme.auth.token';

  final FlutterSecureStorage _storage;

  /// Cached in memory so the Dio interceptor stays synchronous — reading the
  /// Keychain on every request would add latency to each call.
  String? _token;
  bool _loaded = false;

  /// Broadcasts session expiry (401) — the router listens and bounces to /login.
  /// Replaces the web app's `window.dispatchEvent('auth:session-expired')`.
  final _expired = StreamController<void>.broadcast();
  Stream<void> get onSessionExpired => _expired.stream;

  /// Broadcasts a mid-session restriction (403), carrying the banner message
  /// to show on the login screen.
  final _restricted = StreamController<String>.broadcast();
  Stream<String> get onRestricted => _restricted.stream;

  Future<void> load() async {
    if (_loaded) return;
    _token = await _storage.read(key: _tokenKey);
    _loaded = true;
  }

  String? get token => _token;
  bool get isAuthenticated => (_token ?? '').isNotEmpty;

  Future<void> setToken(String token) async {
    _token = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clear() async {
    _token = null;
    await _storage.delete(key: _tokenKey);
  }

  /// 401 with an active token — clear it and tell the router to redirect.
  Future<void> markExpired() async {
    await clear();
    _expired.add(null);
  }

  /// 403 restriction — force an immediate logout and stash the banner message,
  /// matching the web interceptor's behaviour.
  Future<void> markRestricted(String message) async {
    await clear();
    _restricted.add(message);
  }

  void dispose() {
    _expired.close();
    _restricted.close();
  }
}
