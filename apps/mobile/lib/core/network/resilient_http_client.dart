import 'dart:async';

import 'package:http/http.dart' as http;

class NetworkException implements Exception {
  const NetworkException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ResilientHttpClient {
  ResilientHttpClient(
    this._client, {
    this.timeout = const Duration(seconds: 8),
    this.maxAttempts = 2,
    Future<void> Function(Duration)? delay,
  }) : _delay = delay ?? Future<void>.delayed;

  final http.Client _client;
  final Duration timeout;
  final int maxAttempts;
  final Future<void> Function(Duration) _delay;

  Future<http.Response> get(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    Object? lastError;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final response = await _client
            .get(uri, headers: {'Accept': 'application/json', ...headers})
            .timeout(timeout);
        if (!_isRetryable(response.statusCode) || attempt == maxAttempts - 1) {
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw NetworkException(
              'El proveedor respondió con HTTP ${response.statusCode}.',
              statusCode: response.statusCode,
            );
          }
          return response;
        }
      } on NetworkException {
        rethrow;
      } on TimeoutException catch (error) {
        lastError = error;
      } on http.ClientException catch (error) {
        lastError = error;
      }
      if (attempt < maxAttempts - 1) {
        await _delay(Duration(milliseconds: 250 * (attempt + 1)));
      }
    }
    throw NetworkException(
      lastError is TimeoutException
          ? 'La consulta agotó el tiempo de espera.'
          : 'No fue posible conectar con el proveedor.',
    );
  }

  bool _isRetryable(int statusCode) => statusCode == 429 || statusCode >= 500;
}
