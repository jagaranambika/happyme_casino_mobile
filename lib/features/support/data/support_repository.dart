// POST /support/request — raises a Zendesk ticket server-side, so no Zendesk
// login is needed on the client. Mirrors SupportRequestModal.tsx's payload.

import '../../../core/network/api_client.dart';
import '../../../core/network/endpoints.dart';
import '../../auth/data/models/auth_models.dart';

class SupportRepository {
  const SupportRepository(this._api);

  final ApiClient _api;

  Future<void> submitRequest({
    required String firstName,
    required String lastName,
    required String email,
    required String description,
    String dob = '',
    String address = '',
    String issueType = '',
    String issueTypeLabel = '',
    UserProfile? profile,
  }) {
    return _api.post(
      Endpoints.supportRequest,
      body: {
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': email.trim(),
        'dob': dob,
        'address': address,
        'issueType': issueType,
        'issueTypeLabel': issueTypeLabel,
        'description': description.trim(),
        // The backend routes signed-in tickets differently, so it needs to know.
        'loggedIn': profile != null,
        'userId': profile?.publicUserId ?? '',
        'username': profile?.nickname ?? '',
      },
    );
  }
}
