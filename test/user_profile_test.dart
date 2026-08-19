import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/features/auth/data/models/auth_models.dart';

void main() {
  group('UserProfile.fromJson', () {
    test('reads the flat /user/me shape', () {
      // Key subset, verbatim from GET /user/me.
      final profile = UserProfile.fromJson({
        'success': true,
        'data': {
          'public_user_id': 'VQXN349R',
          'account': 'player@example.com',
          'first_name': 'Jane',
          'last_name': 'Doe',
          'nickname': 'Ace',
          'line_1': '1 Main St',
          'city': 'Austin',
          'province': 'TX',
          'zip': '78701',
          'is_first_login': false,
        },
      });

      // /user/me calls the email `account`; /login nests it as identify_data.
      expect(profile.email, 'player@example.com');
      expect(profile.publicUserId, 'VQXN349R');
      expect(profile.firstName, 'Jane');
      expect(profile.nickname, 'Ace');
      expect(profile.greetingName, 'Ace');
      expect(profile.raw['line_1'], '1 Main St');
    });

    test('reads the nested /login shape', () {
      final profile = UserProfile.fromJson({
        'data': {
          'nickname': '',
          'token': 'jwt',
          'identify_data': {
            'email': 'player@example.com',
            'first_name': 'Jane',
            'public_user_id': 'VQXN349R',
          },
        },
      });

      expect(profile.email, 'player@example.com');
      expect(profile.firstName, 'Jane');
      expect(profile.publicUserId, 'VQXN349R');
      // Empty nickname must not produce "Hello, ".
      expect(profile.greetingName, 'Jane');
    });

    test('falls back to "there" with nothing to go on', () {
      expect(UserProfile.fromJson({'data': {}}).greetingName, 'there');
    });
  });
}
