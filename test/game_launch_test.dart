import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/features/game/data/game_launch.dart';

void main() {
  group('providerFrom', () {
    test('recognises vegas, defaults to revolver', () {
      // GamePlay.tsx defaults the query param to "revolver".
      expect(providerFrom('vegas'), GameProvider.vegas);
      expect(providerFrom('VEGAS'), GameProvider.vegas);
      expect(providerFrom('revolver'), GameProvider.revolver);
      expect(providerFrom('something-else'), GameProvider.revolver);
      expect(providerFrom(null), GameProvider.revolver);
    });
  });

  group('play URL', () {
    // What playGame builds and the router must parse back out.
    test('round-trips ids and names that need escaping', () {
      final uri = Uri.parse(
        '/play/${Uri.encodeComponent('multiplier_man')}'
        '?provider=revolver&currency=GC'
        '&name=${Uri.encodeComponent("Parrots of the Caribbean")}',
      );

      expect(uri.pathSegments, ['play', 'multiplier_man']);
      expect(uri.queryParameters['provider'], 'revolver');
      expect(uri.queryParameters['currency'], 'GC');
      expect(uri.queryParameters['name'], 'Parrots of the Caribbean');
    });
  });

  group('checkout URL', () {
    test('carries the package figures the confirm screen shows', () {
      final uri = Uri(
        path: '/payin',
        queryParameters: {
          'amount': '11.99',
          'gc': '324000',
          'sc': '18.00',
          'description': 'Special Discount',
        },
      );
      final parsed = Uri.parse(uri.toString());

      expect(parsed.path, '/payin');
      expect(parsed.queryParameters['amount'], '11.99');
      expect(parsed.queryParameters['gc'], '324000');
      expect(parsed.queryParameters['description'], 'Special Discount');
    });
  });
}
