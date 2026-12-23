import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/app_exception.dart';

/// Reads JSON from DummyJSON.
///
/// Socket failures are detected by type name so this file can compile for
/// web, where `dart:io` is unavailable.
abstract class ApiClient {
  Future<Map<String, dynamic>> get(String path);
}

class HttpApiClient implements ApiClient {
  HttpApiClient({http.Client? client, this.baseUrl = 'https://dummyjson.com'})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const timeout = Duration(seconds: 15);

  @override
  Future<Map<String, dynamic>> get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ServerException('Request failed (${response.statusCode}).');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const ServerException('Unexpected response from the server.');
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    } on FormatException {
      throw const ServerException('The server returned an unreadable response.');
    } catch (error) {
      if (_isNetworkError(error)) throw const NetworkException();
      throw const ServerException('Something went wrong. Please try again.');
    }
  }
}

bool _isNetworkError(Object error) {
  final name = error.runtimeType.toString();
  return name == 'SocketException' ||
      name == 'HandshakeException' ||
      name == 'HttpException' ||
      name == 'ClientException';
}
