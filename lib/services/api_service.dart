import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:viet_du_ky/utils/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      statusCode == null ? message : 'HTTP $statusCode: $message';
}

class ApiService {
  static final ApiService instance = ApiService._();

  final http.Client _client;
  final Uri? _baseUri;

  ApiService({
    http.Client? client,
    String? baseUrl,
  }) : this._(client: client, baseUrl: baseUrl);

  ApiService._({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUri = _parseBaseUrl(baseUrl ?? AppConfig.apiBaseUrl);

  bool get isConfigured => _baseUri != null;

  Future<dynamic> getJson(
    String endpoint, {
    Map<String, String>? queryParameters,
    String? accessToken,
  }) {
    return _send(
      'GET',
      endpoint,
      queryParameters: queryParameters,
      accessToken: accessToken,
    );
  }

  Future<dynamic> postJson(
    String endpoint, {
    Object? body,
    String? accessToken,
  }) {
    return _send('POST', endpoint, body: body, accessToken: accessToken);
  }

  Future<dynamic> putJson(
    String endpoint, {
    Object? body,
    String? accessToken,
  }) {
    return _send('PUT', endpoint, body: body, accessToken: accessToken);
  }

  Future<dynamic> deleteJson(
    String endpoint, {
    Object? body,
    String? accessToken,
  }) {
    return _send('DELETE', endpoint, body: body, accessToken: accessToken);
  }

  Future<dynamic> _send(
    String method,
    String endpoint, {
    Map<String, String>? queryParameters,
    Object? body,
    String? accessToken,
  }) async {
    final baseUri = _baseUri;
    if (baseUri == null) {
      throw const ApiException(
        'API chưa được cấu hình. Chạy ứng dụng với --dart-define=API_BASE_URL=https://your-api-host.',
      );
    }

    final path = endpoint.startsWith('/') ? endpoint.substring(1) : endpoint;
    var uri = baseUri.resolve(path);
    if (queryParameters != null) {
      uri = uri.replace(queryParameters: queryParameters);
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };
    final encodedBody = body == null ? null : jsonEncode(body);

    final response = switch (method) {
      'GET' => await _client.get(uri, headers: headers),
      'POST' => await _client.post(uri, headers: headers, body: encodedBody),
      'PUT' => await _client.put(uri, headers: headers, body: encodedBody),
      'DELETE' =>
        await _client.delete(uri, headers: headers, body: encodedBody),
      _ => throw ArgumentError.value(method, 'method', 'Unsupported HTTP method'),
    };

    final responseBody = utf8.decode(response.bodyBytes);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _errorMessage(responseBody),
        statusCode: response.statusCode,
      );
    }
    if (responseBody.trim().isEmpty) return null;

    try {
      return jsonDecode(responseBody);
    } on FormatException catch (error) {
      throw ApiException('API trả về JSON không hợp lệ: ${error.message}');
    }
  }

  String _errorMessage(String responseBody) {
    if (responseBody.trim().isEmpty) return 'Yêu cầu API thất bại.';
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'] ?? decoded['title'] ?? decoded['detail'];
        if (message is String && message.isNotEmpty) return message;
      }
    } on FormatException {
      return responseBody;
    }
    return responseBody;
  }

  static Uri? _parseBaseUrl(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return null;

    final uri = Uri.tryParse(cleaned);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw ArgumentError.value(
        value,
        'baseUrl',
        'Must be an absolute HTTP or HTTPS URL.',
      );
    }
    return uri.replace(
      path: uri.path.endsWith('/') ? uri.path : '${uri.path}/',
      query: null,
      fragment: null,
    );
  }

  void close() => _client.close();
}
