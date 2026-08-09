// Supplies the deviceId / deviceName pair that /login and /auth/verify-device-otp
// require. The web app derives deviceId from a FingerprintJS visitor id
// (utils/finger-print.ts); on mobile the OS already gives us a stable per-install
// identifier, which is both more reliable and less invasive.

import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? plugin})
      : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  String? _cachedId;
  String? _cachedName;

  Future<String> deviceId() async {
    if (_cachedId != null) return _cachedId!;
    await _resolve();
    return _cachedId ?? 'unknown-device';
  }

  /// Matches the web app's `osName` from react-device-detect.
  Future<String> deviceName() async {
    if (_cachedName != null) return _cachedName!;
    await _resolve();
    return _cachedName ?? (Platform.isIOS ? 'iOS' : 'Android');
  }

  Future<void> _resolve() async {
    try {
      if (Platform.isIOS) {
        final info = await _plugin.iosInfo;
        // identifierForVendor is stable while any app from this vendor stays
        // installed, and resets on full uninstall — the right lifetime for a
        // "remember this device" OTP check.
        _cachedId = info.identifierForVendor ?? 'ios-unknown';
        _cachedName = 'iOS';
      } else if (Platform.isAndroid) {
        final info = await _plugin.androidInfo;
        _cachedId = info.id;
        _cachedName = 'Android';
      } else {
        _cachedId = 'unsupported-platform';
        _cachedName = Platform.operatingSystem;
      }
    } catch (_) {
      // Never block sign-in on device introspection.
      _cachedId ??= 'unknown-device';
      _cachedName ??= Platform.operatingSystem;
    }
  }
}
