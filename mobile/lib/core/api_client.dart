import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// غلاف رقيق حول package:http يوحّد:
/// - إضافة عنوان الخادم وترويسة المصادقة
/// - قراءة شكل الاستجابة الموحّد { success, message, data, errors }
/// - تحويل أي خطأ إلى ApiException برسالة عربية/إنجليزية مفهومة
class ApiClient {
  ApiClient({http.Client? httpClient, this.baseUrl = ApiConfig.baseUrl})
      : _http = httpClient ?? http.Client();

  final http.Client _http;
  final String baseUrl;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    String? token,
  }) {
    final Uri uri = Uri.parse('$baseUrl$path').replace(
      queryParameters: query == null || query.isEmpty ? null : query,
    );
    return _send(() => _http.get(uri, headers: _headers(token)));
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    final Uri uri = Uri.parse('$baseUrl$path');
    return _send(
      () => _http.post(uri, headers: _headers(token), body: jsonEncode(body ?? {})),
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    final Uri uri = Uri.parse('$baseUrl$path');
    return _send(
      () => _http.put(uri, headers: _headers(token), body: jsonEncode(body ?? {})),
    );
  }

  Map<String, String> _headers(String? token) {
    return <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> _send(Future<http.Response> Function() request) async {
    late final http.Response response;

    try {
      response = await request().timeout(ApiConfig.requestTimeout);
    } on SocketException {
      throw ApiException('Cannot reach the server. Check your internet connection and API address.');
    } on TimeoutException {
      throw ApiException('The server took too long to respond. Please try again.');
    }

    final Map<String, dynamic> payload = _decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }

    throw ApiException(
      (payload['message'] as String?) ?? 'Something went wrong. Please try again.',
      statusCode: response.statusCode,
      fieldErrors: _parseFieldErrors(payload['errors']),
    );
  }

  Map<String, dynamic> _decode(String body) {
    if (body.isEmpty) return <String, dynamic>{};
    try {
      final Object? decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{'message': 'Unexpected response from the server.'};
    }
  }

  Map<String, List<String>> _parseFieldErrors(Object? errors) {
    if (errors is! Map) return const <String, List<String>>{};

    final Map<String, List<String>> parsed = <String, List<String>>{};
    errors.forEach((Object? key, Object? value) {
      if (key is! String) return;
      if (value is List) {
        parsed[key] = value.map((Object? item) => item.toString()).toList(growable: false);
      } else if (value != null) {
        parsed[key] = <String>[value.toString()];
      }
    });
    return parsed;
  }

  void dispose() => _http.close();
}