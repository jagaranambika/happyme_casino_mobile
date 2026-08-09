// Ports the zod schemas used by the web auth screens, so both clients reject
// the same input with the same wording.

abstract final class Validators {
  const Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// Signup rule from src/pages/components/Signup.tsx:
  /// 10–72 chars, one lower, one upper, one digit, one symbol.
  static final RegExp strongPassword = RegExp(
    r'^(?=.{10,72}$)(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).*$',
  );

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Email is required';
    if (!_email.hasMatch(v)) return 'Invalid email address';
    return null;
  }

  /// Login rule — deliberately looser than signup, matching loginSchema.
  static String? loginPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    if (v.length > 50) return 'Password is too long';
    return null;
  }

  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (!strongPassword.hasMatch(v)) {
      return 'Use 10+ characters with upper, lower, a number and a symbol';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? required(String? value, String label) {
    if ((value ?? '').trim().isEmpty) return '$label is required';
    return null;
  }

  static String? otp(String? value, {int length = 6}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Verification code is required';
    if (v.length != length) return 'Enter the $length-digit code';
    if (!RegExp(r'^\d+$').hasMatch(v)) return 'Code must be digits only';
    return null;
  }

  static String? phoneNumber(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\+?[0-9\s\-()]{7,20}$').hasMatch(v)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  /// 0–4, matching getStrength() in ResetPassword.tsx.
  static int passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return score;
  }
}
