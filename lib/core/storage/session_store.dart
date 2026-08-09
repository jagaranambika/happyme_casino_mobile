// Mirrors the web app's `sessionStorage.setItem("registeredEmail", …)`, which
// carries the account across the signup → email-sent → verify-otp hop and the
// login → verify-otp hop.
//
// In-memory only, on purpose: it should not survive an app restart, exactly
// like sessionStorage does not survive a tab close.
class SessionStore {
  String? _pendingAccount;

  /// Email awaiting verification (OTP, email link, or phone step).
  String? get pendingAccount => _pendingAccount;
  set pendingAccount(String? value) => _pendingAccount = value;

  /// Password-reset token, when the app is opened from a deep link.
  String? resetToken;

  void clear() {
    _pendingAccount = null;
    resetToken = null;
  }
}
