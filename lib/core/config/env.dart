// Mirrors the web app's VITE_API_BASE_URL + VITE_AUTH_BASE pair.
//
// Values come from --dart-define so the same binary can target dev/staging/prod:
//   flutter run --dart-define=API_BASE_URL=https://dev.happymecasino.com
abstract final class Env {
  const Env._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dev.happymecasino.com',
  );

  static const String authBase = String.fromEnvironment(
    'AUTH_BASE',
    defaultValue: '/api/',
  );

  /// Full prefix every request is resolved against, e.g.
  /// `https://dev.happymecasino.com/api/`.
  static String get baseUrl => '$apiBaseUrl$authBase';
}
