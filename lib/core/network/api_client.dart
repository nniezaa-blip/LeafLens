import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:lextari/core/config/app_config.dart';
import 'package:lextari/core/errors/error_handler.dart';
import 'package:lextari/core/errors/failures.dart';

/// HTTP client for FastAPI backend.
///
/// Attaches user JWT to every request if available.
/// Throws typed Failures that Riverpod providers catch in the UI layer.
class ApiClient {
  /// Creates an [ApiClient] with an optional custom [baseUrl].
  /// Defaults to [AppConfig.apiUrl].
  ApiClient({String? baseUrl}) : baseUrl = baseUrl ?? AppConfig.apiUrl;

  /// The base URL for all HTTP requests (no trailing slash).
  final String baseUrl;

  /// The JWT token to attach as a Bearer header, or null if not authenticated.
  String? token;

  /// Invoked when the backend rejects [token] with 401, so the persisted
  /// session can be dropped. Set by the auth layer on wiring.
  Future<void> Function()? onSessionExpired;

  Map<String, String> get _headers {
    final h = <String, String>{'Content-Type': 'application/json'};
    if (token != null) {
      h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  /// Sends a GET request to [path] with optional query [params].
  /// Returns the decoded JSON body as a map.
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? params,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: params);
    try {
      final response = await http
          .get(uri, headers: _headers)
          .timeout(AppConfig.requestTimeout);
      return _handle(response);
    } on TimeoutException {
      throw const NetworkFailure();
    }
  }

  /// Sends a POST request to [path] with an optional JSON [body].
  /// Uses the auth header if [token] is set.
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await http
          .post(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConfig.requestTimeout);
      return _handle(response);
    } on TimeoutException {
      throw const NetworkFailure();
    }
  }

  /// Sends a PUT request to [path] with an optional JSON [body].
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await http
          .put(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConfig.requestTimeout);
      return _handle(response);
    } on TimeoutException {
      throw const NetworkFailure();
    }
  }

  /// Sends a DELETE request to [path] with an optional JSON [body].
  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await http
          .delete(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConfig.requestTimeout);
      return _handle(response);
    } on TimeoutException {
      throw const NetworkFailure();
    }
  }

  /// POST without auth header (for login/register).
  Future<Map<String, dynamic>> postPublic(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(AppConfig.requestTimeout);
      return _handle(response);
    } on TimeoutException {
      throw const NetworkFailure();
    }
  }

  Map<String, dynamic> _handle(http.Response response) {
    if (response.statusCode == 401) {
      if (token == null) {
        // No session — request rejected by backend.
        throw const AuthFailure('Session expired. Please log in again.');
      }
      token = null;
      unawaited(onSessionExpired?.call());
      ErrorHandler.handleSilent(const SessionExpiredFailure());
      throw const SessionExpiredFailure();
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      final failure = ApiFailure(response.statusCode, response.body);
      // 5xx → full report (toast + metrics), others → silent (handled by UI).
      if (response.statusCode >= 500) {
        ErrorHandler.handle(failure);
      } else {
        ErrorHandler.handleSilent(failure);
      }
      throw failure;
    }
    if (response.body.isEmpty) return {};
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
