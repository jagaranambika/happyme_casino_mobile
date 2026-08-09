import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/core/network/api_exception.dart';

DioException _errorWith(int status, Object body) {
  final options = RequestOptions(path: '/register');
  return DioException(
    requestOptions: options,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  group('ApiException.fromDio', () {
    test('prefers per-field details over the generic envelope message', () {
      // Verbatim from POST /api/register with a bad body.
      final e = ApiException.fromDio(_errorWith(400, {
        'success': false,
        'error': {
          'code': 'VALIDATION_ERROR',
          'message': 'Invalid request body',
          'details': [
            {
              'field': 'account',
              'issue': 'string.email',
              'message': '"account" must be a valid email',
            },
            {
              'field': 'password',
              'issue': 'string.pattern.base',
              'message':
                  'password must be 10-72 chars with upper, lower, number, and symbol',
            },
          ],
        },
      }));

      expect(e.message, contains('must be a valid email'));
      expect(e.message, contains('10-72 chars'));
      expect(e.message, isNot(contains('Invalid request body')));
      expect(e.fieldErrors['account'], '"account" must be a valid email');
      expect(e.fieldErrors.keys, containsAll(['account', 'password']));
    });

    test('falls back to error.message when there are no details', () {
      final e = ApiException.fromDio(_errorWith(404, {
        'success': false,
        'error': {'code': 'NOT_FOUND', 'message': 'Not Found'},
      }));

      expect(e.message, 'Not Found');
      expect(e.isMissingEndpoint, isTrue);
      expect(e.fieldErrors, isEmpty);
    });

    test('reads the top-level message shape used by /login', () {
      final e = ApiException.fromDio(_errorWith(
        500,
        {'success': false, 'message': 'Login failed. Please try again.'},
      ));

      expect(e.message, 'Login failed. Please try again.');
      expect(e.isMissingEndpoint, isFalse);
    });

    test('reads the legacy msg shape used by /reset-password', () {
      final e = ApiException.fromDio(_errorWith(
        400,
        {'retcode': 400, 'msg': "Unknown column 'last_activity_at'"},
      ));

      expect(e.message, contains('last_activity_at'));
    });

    test('a 404 on a deployed-but-missing route is not a restriction', () {
      final e = ApiException.fromDio(_errorWith(404, {
        'success': false,
        'error': {'code': 'NOT_FOUND', 'message': 'Not Found'},
      }));

      expect(e.isRestriction, isFalse);
      expect(e.isGeoBlocked, isFalse);
    });
  });
}
