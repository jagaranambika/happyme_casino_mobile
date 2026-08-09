// Every path is relative to Env.baseUrl and matches the web app 1-to-1, so the
// two clients stay in sync when the backend changes.
abstract final class Endpoints {
  const Endpoints._();

  /// POST — body: account, password, deviceId, deviceName, session.
  /// Query: latitude, longitude. Returns either `{ requiresOtp }` or
  /// `{ data: { token } }`.
  static const String login = 'login';

  /// POST — body: account, password, referral_code?, session.
  /// Query: latitude, longitude.
  static const String register = 'register';

  /// POST — body: account. Sends the password-reset email.
  /// Named "reset-password" on the backend, but it only *requests* the reset.
  static const String requestPasswordReset = 'reset-password';

  /// POST — body: token, password, session. Commits the new password.
  static const String commitPasswordReset = 'emailModifyPassword';

  /// POST — body: otp, account, deviceId, deviceName, session → `{ data: { token } }`.
  static const String verifyDeviceOtp = 'auth/verify-device-otp';

  /// POST — body: phoneNumber, account.
  static const String verifyPhoneNumber = 'auth/verify-phone-number';

  /// POST — body: account. Re-sends the verification email.
  static const String resendVerification = 'resend-verification';

  /// GET — the signed-in player's profile.
  static const String me = 'user/me';

  /// GET — gold/sweep balances shown in the lobby header (≈ useUserProfile's
  /// `/wallet-balance` query).
  static const String walletBalance = 'wallet-balance';

  /// GET — every lobby rail in one payload (≈ useLobbyGames). Works without a
  /// token; sending one adds the `continuePlaying` rail.
  static const String lobbyDashboard = 'lobby/dashboard';

  /// GET — coin packages for the lobby's Quick Buy strip.
  static const String quickBuy = 'coin-packages/quick-buy';

  /// POST — flips is_first_login off after the welcome flow.
  static const String onboardingComplete = 'user/onboarding-complete';
}
