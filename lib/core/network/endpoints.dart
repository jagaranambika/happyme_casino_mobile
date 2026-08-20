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

  /// POST — raises a support ticket (Zendesk, server-side). Works signed out,
  /// which is the point: someone locked out of their account still needs it.
  static const String supportRequest = 'support/request';

  /// GET — the full coin-package catalogue behind Get Coins.
  static const String coinPackages = 'coin-packages';

  /// Account History tabs.
  static const String payins = 'breeze/payins';
  static const String payouts = 'breeze/payouts';
  static const String walletTransactions = 'wallet-transactions';

  /// POST — Account Details form.
  static const String updateProfile = 'updateProfile';

  /// Redeem — Breeze cash payouts and the Prizeout gift-card widget session.
  static const String breezeCustomerStatus = 'breeze/customer/status';
  static const String breezeCustomer = 'breeze/customer';
  static const String breezePayout = 'breeze/payout';
  static const String prizeoutSession = 'prizeout/session';

  /// Phone verification. Gates game launch — the backend answers
  /// PHONE_VERIFICATION_REQUIRED until the number is confirmed. These are the
  /// live routes; the older `auth/verify-phone-number` is not deployed.
  static const String sendPhoneOtp = 'phone-verification/send-otp';
  static const String verifyPhoneOtp = 'phone-verification/verify-otp';

  /// Game launch. Both answer with a hosted URL the client opens.
  static const String revolverLaunch = 'revolver/launch';
  static const String vegasLaunch = 'integrations/vegas-gaming/launch';

  /// POST — Breeze deposit; returns the hosted checkout page.
  static const String breezePayin = 'breeze/payin';

  /// Promotions behind the lobby popups and rail.
  static const String dailyMissionStatus = 'daily-mission/status';
  static const String gcLoyaltyStatus = 'gc-loyalty/status';
  static const String subscriptionPlans = 'subscriptions/plans';
  static const String rewardExtraPlans = 'reward-extra/plans';
  static const String referralProfile = 'referral/profile';

  /// Daily Bonus streak. Not deployed on dev yet — both 404 — so callers
  /// treat that as "feature unavailable" rather than an error.
  static const String bonusStatus = 'bonus/status';
  static const String bonusClaim = 'bonus/claim';

  /// POST — flips is_first_login off after the welcome flow.
  static const String onboardingComplete = 'user/onboarding-complete';
}
