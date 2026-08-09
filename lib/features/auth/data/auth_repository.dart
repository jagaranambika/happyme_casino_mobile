// All auth network calls in one place — the Flutter counterpart of the
// useHappyMeMutation hooks scattered across the web auth screens.
//
// Payloads are built here (device id, device name, coordinates) so no screen has
// to remember which endpoint wants which envelope fields.

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/endpoints.dart';
import '../../../core/utils/device_info.dart';
import '../../../core/utils/geolocation.dart';
import 'models/auth_models.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient api,
    required DeviceInfoService deviceInfo,
    required GeolocationService geolocation,
  })  : _api = api,
        _deviceInfo = deviceInfo,
        _geolocation = geolocation;

  final ApiClient _api;
  final DeviceInfoService _deviceInfo;
  final GeolocationService _geolocation;

  Future<Map<String, dynamic>> _coordQuery() async {
    final coords = await _geolocation.current();
    return {'latitude': coords.lat, 'longitude': coords.lng};
  }

  Future<LoginResult> login({
    required String account,
    required String password,
  }) async {
    final json = await _api.post(
      Endpoints.login,
      query: await _coordQuery(),
      body: {
        'account': account,
        'password': password,
        'deviceId': await _deviceInfo.deviceId(),
        'deviceName': await _deviceInfo.deviceName(),
        // The web app also sends a SEON fraud-session token here. There is no
        // SEON Flutter SDK wired up yet, so it is omitted; the backend treats
        // it as optional. See README "Not yet ported".
      },
    );
    return LoginResult.fromJson(json);
  }

  Future<RegisterResult> register({
    required String account,
    required String password,
    String? referralCode,
  }) async {
    final json = await _api.post(
      Endpoints.register,
      query: await _coordQuery(),
      body: {
        'account': account,
        'password': password,
        if (referralCode != null && referralCode.trim().isNotEmpty)
          'referral_code': referralCode.trim(),
      },
    );
    return RegisterResult.fromJson(json, account);
  }

  /// Step 1 of the reset flow — emails the player a reset link.
  Future<void> requestPasswordReset(String account) =>
      _api.post(Endpoints.requestPasswordReset, body: {'account': account});

  /// Step 2 — commits the new password using the token from that email link.
  Future<void> commitPasswordReset({
    required String token,
    required String password,
  }) =>
      _api.post(
        Endpoints.commitPasswordReset,
        body: {'token': token, 'password': password},
      );

  Future<OtpResult> verifyDeviceOtp({
    required String account,
    required String otp,
  }) async {
    final json = await _api.post(
      Endpoints.verifyDeviceOtp,
      body: {
        'otp': otp,
        'account': account,
        'deviceId': await _deviceInfo.deviceId(),
        'deviceName': await _deviceInfo.deviceName(),
      },
    );
    return OtpResult.fromJson(json);
  }

  /// Requests the SMS code. Returns false when the backend has no such route
  /// yet — `/auth/verify-phone-number` currently 404s on dev, which is why the
  /// same call is commented out in the web app's VerifyPhoneNumber.tsx. The
  /// caller falls through to the OTP screen in that case rather than trapping
  /// the player on a dead end.
  Future<bool> verifyPhoneNumber({
    required String account,
    required String phoneNumber,
  }) async {
    try {
      await _api.post(
        Endpoints.verifyPhoneNumber,
        body: {
          'account': account,
          'phoneNumber': phoneNumber,
          'deviceId': await _deviceInfo.deviceId(),
          'deviceName': await _deviceInfo.deviceName(),
        },
      );
      return true;
    } on ApiException catch (e) {
      if (e.isMissingEndpoint) return false;
      rethrow;
    }
  }

  /// Same story as [verifyPhoneNumber] — `/resend-verification` is not
  /// deployed, so report it rather than showing the player a raw "Not Found".
  Future<bool> resendVerification(String account) async {
    try {
      await _api.post(Endpoints.resendVerification, body: {'account': account});
      return true;
    } on ApiException catch (e) {
      if (e.isMissingEndpoint) return false;
      rethrow;
    }
  }

  Future<UserProfile> me() async =>
      UserProfile.fromJson(await _api.get(Endpoints.me));

  Future<void> completeOnboarding() =>
      _api.post(Endpoints.onboardingComplete, body: const {});
}
