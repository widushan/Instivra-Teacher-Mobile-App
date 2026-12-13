import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  const ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _http;
  final Future<String?> Function() tokenProvider;

  ApiClient({
    required this.tokenProvider,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  Uri _buildUri(String path, [Map<String, dynamic>? queryParams]) {
    final normalizedBase = ApiConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath');

    if (queryParams == null || queryParams.isEmpty) {
      return uri;
    }

    final cleanQuery = <String, String>{};
    queryParams.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        cleanQuery[key] = value.toString();
      }
    });

    return uri.replace(queryParameters: cleanQuery);
  }

  Future<Map<String, String>> _buildHeaders({
    bool includeAuth = true,
    String? overrideToken,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (includeAuth) {
      final token = overrideToken ?? await tokenProvider();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
    String? overrideToken,
  }) async {
    try {
      final response = await _http
          .get(
            _buildUri(path, query),
            headers: await _buildHeaders(
              includeAuth: auth,
              overrideToken: overrideToken,
            ),
          )
          .timeout(const Duration(seconds: 55));
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Server took too long to respond. If hosted on Render Free, wait a few seconds and try again.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Unable to connect to Instivra server. Please check your internet connection.',
      );
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    String? overrideToken,
  }) async {
    try {
      final response = await _http
          .post(
            _buildUri(path),
            headers: await _buildHeaders(
              includeAuth: auth,
              overrideToken: overrideToken,
            ),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 55));
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Server took too long to respond. If hosted on Render Free, wait a few seconds and try again.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Unable to connect to Instivra server. Please check your internet connection.',
      );
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final response = await _http
          .put(
            _buildUri(path),
            headers: await _buildHeaders(includeAuth: auth),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 55));
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException('Request timed out. Please try again.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Unable to connect to Instivra server. Please check your internet connection.',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic>? parsed;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        parsed = decoded;
      }
    } catch (_) {
      parsed = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return parsed ?? <String, dynamic>{'success': true, 'data': null};
    }

    String message = 'Something went wrong (HTTP ${response.statusCode}).';
    Map<String, dynamic>? errors;

    if (parsed != null) {
      if (parsed['errors'] is Map<String, dynamic>) {
        errors = parsed['errors'] as Map<String, dynamic>;
        for (final val in errors.values) {
          if (val is List && val.isNotEmpty && val.first is String) {
            message = val.first as String;
            break;
          }
        }
      }
      if (errors == null && parsed['message'] is String) {
        message = parsed['message'] as String;
      }
    }

    throw ApiException(message, statusCode: response.statusCode, errors: errors);
  }
}
