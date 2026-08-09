// Shapes for GET /lobby/dashboard — the live game rails.
// Mirrors src/types/games.ts + useLobbyGames.ts in the web app.

class LobbyGame {
  const LobbyGame({
    required this.key,
    required this.launchId,
    required this.name,
    required this.image,
    required this.provider,
    required this.vendor,
  });

  final String key;
  final String launchId;
  final String name;

  /// Absolute URL. Empty when the backend has no artwork for the title, which
  /// the UI renders as a placeholder tile rather than a broken image.
  final String image;
  final String provider;
  final String vendor;

  bool get hasImage => image.startsWith('http');

  factory LobbyGame.fromJson(Map<String, dynamic> json) => LobbyGame(
        key: json['key']?.toString() ?? '',
        launchId: json['launchId']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        image: json['image']?.toString() ?? '',
        provider: json['provider']?.toString() ?? '',
        vendor: json['vendor']?.toString() ?? '',
      );
}

/// One rail per key, in the order the lobby renders them.
class LobbySections {
  const LobbySections({
    this.featuredGames = const [],
    this.hottestGames = const [],
    this.newReleases = const [],
    this.buyingFeatures = const [],
    this.topGames = const [],
    this.bestOfHappyMe = const [],
    this.revolverGames = const [],
    this.allGames = const [],
    this.continuePlaying,
  });

  final List<LobbyGame> featuredGames;
  final List<LobbyGame> hottestGames;
  final List<LobbyGame> newReleases;
  final List<LobbyGame> buyingFeatures;
  final List<LobbyGame> topGames;
  final List<LobbyGame> bestOfHappyMe;
  final List<LobbyGame> revolverGames;
  final List<LobbyGame> allGames;

  /// Only present when a JWT was sent — the backend has no history for guests.
  final List<LobbyGame>? continuePlaying;

  static const LobbySections empty = LobbySections();

  factory LobbySections.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : json;

    List<LobbyGame> rail(String key) {
      final raw = map[key];
      if (raw is! List) return const [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(LobbyGame.fromJson)
          .toList(growable: false);
    }

    final history = map['continuePlaying'];

    return LobbySections(
      featuredGames: rail('featuredGames'),
      hottestGames: rail('hottestGames'),
      newReleases: rail('newReleases'),
      buyingFeatures: rail('buyingFeatures'),
      topGames: rail('topGames'),
      bestOfHappyMe: rail('bestOfHappyMe'),
      revolverGames: rail('revolverGames'),
      allGames: rail('allGames'),
      continuePlaying: history is List ? rail('continuePlaying') : null,
    );
  }
}
