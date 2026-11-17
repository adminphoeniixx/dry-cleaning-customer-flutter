import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'constants/api_constants.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  String? _token;

  void setToken(String? value) => _token = value;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _request('GET', path, query: query);
  Future<dynamic> post(String path, {Object? body}) =>
      _request('POST', path, body: body);
  Future<dynamic> put(String path, {Object? body}) =>
      _request('PUT', path, body: body);
  Future<dynamic> delete(String path, {Object? body}) =>
      _request('DELETE', path, body: body);

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    final queryParameters = <String, String>{
      if (query != null)
        for (final entry in query.entries)
          if (entry.value != null && entry.value.toString().isNotEmpty)
            entry.key: entry.value.toString(),
    };
    final uri = Uri.parse('${ApiConstants.baseUrl}$path').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );
    final headers = <String, String>{
      'Accept': ApiConstants.accept,
      'Content-Type': ApiConstants.contentType,
      if (_token != null && _token!.isNotEmpty)
        'Authorization': 'Bearer $_token',
    };
    try {
      _debugLog('REQUEST  $method $uri');
      if (body != null) _debugLog('BODY     ${jsonEncode(body)}');
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);
      final decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
      _debugLog('RESPONSE ${response.statusCode} $method $uri');
      _debugLog('BODY     ${response.body}');
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _exception(decoded, response.statusCode);
      }
      return decoded;
    } on ApiException catch (error) {
      _debugLog('API ERROR ${error.statusCode ?? ''}: ${error.message}');
      rethrow;
    } catch (error, stackTrace) {
      _debugLog('NETWORK/PARSE ERROR: $error');
      _debugLog('$stackTrace');
      throw const ApiException(
        'Unable to connect. Please check your internet and try again.',
      );
    }
  }

  void _debugLog(String message) {
    if (kDebugMode) debugPrint('[Customer API] $message');
  }

  ApiException _exception(dynamic json, int statusCode) {
    final map = json is Map<String, dynamic> ? json : <String, dynamic>{};
    final errors = <String, List<String>>{};
    if (map['errors'] is Map) {
      (map['errors'] as Map).forEach((key, value) {
        errors['$key'] = value is List
            ? value.map((e) => '$e').toList()
            : ['$value'];
      });
    }
    final message =
        map['message']?.toString() ??
        errors.values
            .expand((value) => value)
            .cast<String?>()
            .firstWhere(
              (value) => value != null,
              orElse: () => 'Something went wrong. Please try again.',
            )!;
    return ApiException(message, statusCode: statusCode, fieldErrors: errors);
  }
}
