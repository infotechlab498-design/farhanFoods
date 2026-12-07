import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../core/constants/env_config.dart';
import '../core/utils/app_exceptions.dart';
import 'auth_service.dart';

/// HTTP client communicating with the Google Apps Script Web App backend.
///
/// Security model:
/// - Every authenticated request includes a fresh Firebase ID Token in the
///   payload/query so Google Apps Script can verify the caller's Firebase UID
///   and resolve roles server-side (never trusting client-supplied role flags).
/// - Never embeds spreadsheet IDs or private credentials in Flutter.
class ApiService {
  final http.Client _client;
  final AuthService _authService;

  ApiService({
    http.Client? client,
    required AuthService authService,
  })  : _client = client ?? http.Client(),
        _authService = authService;

  Uri _buildUri(String action, [Map<String, String>? queryParams]) {
    if (!EnvConfig.isAppsScriptConfigured) {
      throw const AppException(
        'Backend URL is not configured yet. Please set APPS_SCRIPT_BASE_URL in .env or --dart-define.',
        code: 'backend-not-configured',
      );
    }
    final base = Uri.parse(EnvConfig.appsScriptBaseUrl);
    final merged = <String, String>{
      ...base.queryParameters,
      'action': action,
      if (queryParams != null) ...queryParams,
    };
    return base.replace(queryParameters: merged);
  }

  Future<Map<String, dynamic>> get(
    String action, {
    Map<String, String>? params,
    bool requireAuth = false,
  }) async {
    try {
      String? idToken;
      if (requireAuth) {
        idToken = await _authService.getIdToken();
        if (idToken == null || idToken.isEmpty) {
          throw const AppException(
            'Your session has expired. Please sign in again.',
            code: 'unauthenticated',
          );
        }
      }

      final query = <String, String>{
        if (params != null) ...params,
        if (idToken != null) 'idToken': idToken,
      };
      final uri = _buildUri(action, query);

      final response = await _client.get(uri).timeout(AppConstants.apiTimeout);
      return _decodeResponse(response);
    } on AppException {
      rethrow;
    } on SocketException {
      throw const AppException(
        'No internet connection. Please check your network and try again.',
        code: 'network-error',
      );
    } on TimeoutException {
      throw const AppException(
        'Server took too long to respond. Please try again.',
        code: 'timeout',
      );
    } catch (_) {
      throw const AppException(
        'Unable to reach Farhan Foods server. Please try again.',
      );
    }
  }

  Future<Map<String, dynamic>> post(
    String action, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    try {
      String? idToken;
      if (requireAuth) {
        idToken = await _authService.getIdToken();
        if (idToken == null || idToken.isEmpty) {
          throw const AppException(
            'Please sign in to continue.',
            code: 'unauthenticated',
          );
        }
      }

      final uri = _buildUri(action);
      final payload = <String, dynamic>{
        'action': action,
        if (idToken != null) 'idToken': idToken,
        if (body != null) ...body,
      };

      // Google Apps Script Web Apps respond to POST with a 302 redirect to
      // script.googleusercontent.com; we follow redirects safely when needed.
      final request = http.Request('POST', uri)
        ..headers['Content-Type'] = 'text/plain; charset=utf-8'
        ..body = jsonEncode(payload)
        ..followRedirects = false;

      final streamed = await _client.send(request).timeout(AppConstants.apiTimeout);
      var response = await http.Response.fromStream(streamed);

      if (response.statusCode == 302 || response.statusCode == 301) {
        final redirectUrl = response.headers['location'];
        if (redirectUrl != null && redirectUrl.isNotEmpty) {
          response = await _client
              .get(Uri.parse(redirectUrl))
              .timeout(AppConstants.apiTimeout);
        }
      }

      return _decodeResponse(response);
    } on AppException {
      rethrow;
    } on SocketException {
      throw const AppException(
        'No internet connection. Please check your network and try again.',
        code: 'network-error',
      );
    } on TimeoutException {
      throw const AppException(
        'Request timed out. Please try again.',
        code: 'timeout',
      );
    } catch (_) {
      throw const AppException(
        'Something went wrong while communicating with the server.',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode >= 500) {
      throw const AppException(
        'Server error occurred. Please try again shortly.',
        code: 'server-error',
      );
    }
    if (response.body.trim().isEmpty) {
      throw const AppException('Empty response received from server.');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw const AppException(
        'Unexpected server response. Ensure Apps Script is deployed as a Web App.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const AppException('Invalid server response format.');
    }

    final success = decoded['success'] == true;
    final statusCode = decoded['status'] as int? ?? response.statusCode;

    if (!success || statusCode >= 400) {
      final msg = (decoded['message'] ?? 'Request failed. Please try again.')
          .toString();
      final code = decoded['code']?.toString();
      throw AppException(msg, code: code);
    }

    return decoded;
  }
}
