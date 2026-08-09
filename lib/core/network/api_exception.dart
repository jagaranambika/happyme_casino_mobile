import 'package:dio/dio.dart';

/// A backend error flattened into something the UI can render directly.
///
/// The API is inconsistent about where the human-readable message lives — the
/// web app checks `error.message`, then `message`, then `msg` — so the same
/// precedence is applied here in one place.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? data;

  /// True when the backend is telling us this account is suspended, restricted
  /// or self-excluded — the web app renders these inline instead of as a toast.
  bool get isRestriction {
    final code = statusCode;
    if (code != 403 && code != 423) return false;
    final haystack = '${data?['code'] ?? ''} $message'.toLowerCase();
    return haystack.contains('suspend') ||
        haystack.contains('restrict') ||
        haystack.contains('exclu') ||
        haystack.contains('take a break');
  }

  /// SEON geo enforcement. All geo-block messages share this phrase, and they
  /// arrive as both 400 and 403, so match on the message like the web app does.
  bool get isGeoBlocked =>
      data?['geoBlocked'] == true ||
      message.toLowerCase().contains('your current location');

  /// True when the route itself is missing from the backend. Some auth routes
  /// exist in the web app's source but were never deployed, so callers decide
  /// whether that is fatal or something to fall through.
  bool get isMissingEndpoint => statusCode == 404;

  /// Per-field validation failures, keyed by field name. The backend answers a
  /// bad `/register` body with
  /// `{error: {code: VALIDATION_ERROR, details: [{field, message}]}}`, and the
  /// top-level message on those is a useless "Invalid request body".
  Map<String, String> get fieldErrors {
    final nested = data?['error'];
    if (nested is! Map) return const {};
    final details = nested['details'];
    if (details is! List) return const {};

    return {
      for (final d in details.whereType<Map>())
        if (d['field'] is String && d['message'] is String)
          d['field'] as String: d['message'] as String,
    };
  }

  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    final data = res?.data;
    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};

    String? pick() {
      final nested = map['error'];
      if (nested is Map) {
        // Prefer the per-field messages: "Invalid request body" tells the
        // player nothing, whereas the details say exactly what to fix.
        final details = nested['details'];
        if (details is List) {
          final messages = details
              .whereType<Map>()
              .map((d) => d['message'])
              .whereType<String>()
              .map((m) => m.trim())
              .where((m) => m.isNotEmpty)
              .toSet()
              .toList();
          if (messages.isNotEmpty) return messages.join('\n');
        }
        if (nested['message'] is String) return nested['message'] as String;
      }
      for (final key in ['message', 'msg']) {
        final v = map[key];
        if (v is String && v.trim().isNotEmpty) return v;
      }
      return null;
    }

    return ApiException(
      message: pick() ?? _fallbackFor(e),
      statusCode: res?.statusCode,
      data: map,
    );
  }

  static String _fallbackFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'Cannot reach the server. Check your connection.';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  @override
  String toString() => message;
}
