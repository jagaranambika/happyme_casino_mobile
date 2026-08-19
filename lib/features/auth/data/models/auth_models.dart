// Response/payload shapes for the auth endpoints, matching the TypeScript
// interfaces in the web app (LoginResponse, LoginResponseNew, RegistrationPayload…).

/// `/login` answers one of two ways: either the device is already trusted and we
/// get a token, or the backend wants an OTP first. Modelled as one type with a
/// discriminator so the caller must handle both.
class LoginResult {
  const LoginResult._({this.token, required this.requiresOtp});

  const LoginResult.token(String token)
      : this._(token: token, requiresOtp: false);

  const LoginResult.otpRequired() : this._(requiresOtp: true);

  final String? token;
  final bool requiresOtp;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    // `requiresOtp` arrives as a bool on some builds and the string "true" on
    // others, so treat any truthy-ish value as a yes.
    final flag = json['requiresOtp'] ?? (json['data'] as Map?)?['requiresOtp'];
    if (flag == true || flag == 'true' || flag == 1) {
      return const LoginResult.otpRequired();
    }

    final token = _extractToken(json);
    if (token == null) {
      throw const FormatException('Login succeeded but no token was returned.');
    }
    return LoginResult.token(token);
  }
}

/// The token sits at `data.token` on most endpoints but at the root on a few.
String? _extractToken(Map<String, dynamic> json) {
  final direct = json['token'];
  if (direct is String && direct.isNotEmpty) return direct;

  final data = json['data'];
  if (data is Map) {
    final nested = data['token'];
    if (nested is String && nested.isNotEmpty) return nested;
  }
  return null;
}

class RegisterResult {
  const RegisterResult({required this.email});

  /// Stashed as the pending account so the email-sent screen can show it.
  final String email;

  factory RegisterResult.fromJson(Map<String, dynamic> json, String fallback) {
    final data = json['data'];
    final email = data is Map ? data['email'] : null;
    return RegisterResult(
      email: email is String && email.isNotEmpty ? email : fallback,
    );
  }
}

class OtpResult {
  const OtpResult({required this.token});

  final String token;

  factory OtpResult.fromJson(Map<String, dynamic> json) {
    final token = _extractToken(json);
    if (token == null) {
      throw const FormatException('Verification succeeded but no token was returned.');
    }
    return OtpResult(token: token);
  }
}

class UserProfile {
  const UserProfile({
    required this.raw,
    this.email,
    this.nickname,
    this.firstName,
    this.publicUserId,
    this.isFirstLogin = false,
  });

  final Map<String, dynamic> raw;
  final String? email;
  final String? nickname;
  final String? firstName;

  /// The shareable player ID shown (and copyable) in the side panel.
  final String? publicUserId;

  final bool isFirstLogin;

  /// `nickname || first_name || "there"`, as the side panel greeting does.
  String get greetingName {
    for (final candidate in [nickname, firstName]) {
      if (candidate != null && candidate.trim().isNotEmpty) return candidate;
    }
    return 'there';
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : json;

    // Identity fields sit under `identify_data` on /login and are flattened on
    // some /user/me builds, so check both levels.
    final identity = map['identify_data'];
    final id = identity is Map ? identity : const {};

    String? pick(String key) {
      final direct = map[key];
      if (direct is String && direct.trim().isNotEmpty) return direct;
      final nested = id[key];
      if (nested is String && nested.trim().isNotEmpty) return nested;
      return null;
    }

    return UserProfile(
      raw: map,
      // /login nests it as identify_data.email; /user/me calls it `account`.
      email: pick('email') ?? pick('account'),
      nickname: pick('nickname'),
      firstName: pick('first_name'),
      publicUserId: pick('public_user_id') ?? pick('user_id'),
      isFirstLogin: map['is_first_login'] == true,
    );
  }
}
