// POST /updateProfile — the Account Details form.

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoints.dart';

class AccountRepository {
  const AccountRepository(this._api);

  final ApiClient _api;

  /// Form fields are camelCase; the endpoint wants snake_case, and omits the
  /// optional keys rather than sending empty strings.
  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    String nickname = '',
    String line1 = '',
    String line2 = '',
    String city = '',
    String province = '',
    String zip = '',
  }) {
    String? optional(String value) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return _api.post(Endpoints.updateProfile, body: {
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      if (optional(nickname) != null) 'nickname': nickname.trim(),
      if (optional(line1) != null) 'line_1': line1.trim(),
      if (optional(line2) != null) 'line_2': line2.trim(),
      if (optional(city) != null) 'city': city.trim(),
      if (optional(province) != null) 'province': province.trim(),
      if (optional(zip) != null) 'zip': zip.trim(),
    });
  }
}
