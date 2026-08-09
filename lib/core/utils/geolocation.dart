// Supplies the latitude/longitude query params on /login and /register
// (≈ src/utils/coordinate.ts).
//
// Location is best-effort in the web app — it falls back to 0/0 and lets the
// backend decide — so a denied permission must never block sign-in here either.

import 'package:geolocator/geolocator.dart';

class Coordinates {
  const Coordinates(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static const Coordinates zero = Coordinates(0, 0);

  /// The web app sends these rounded to 2 decimals.
  String get lat => latitude.toStringAsFixed(2);
  String get lng => longitude.toStringAsFixed(2);
}

class GeolocationService {
  Future<Coordinates> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return Coordinates.zero;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return Coordinates.zero;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return Coordinates(position.latitude, position.longitude);
    } catch (_) {
      return Coordinates.zero;
    }
  }
}
