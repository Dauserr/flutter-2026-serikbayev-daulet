import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required this.store,
    http.Client? client,
    this.host = 'openlibrary.org',
    this.onUnauthorized,
    this.sendAuth = true,
  }) : _client = client ?? http.Client();

  final SecureStore store;
  final http.Client _client;
  final String host;
  final VoidCallback? onUnauthorized;
  final bool sendAuth;

  Map<String, String> get headers => const {'Accept': 'application/json'};

  Future<http.Response> get(String path, {Map<String, String>? query}) async {
    final started = DateTime.now();
    final requestHeaders = await _requestHeaders();
    final response = await _send(
      () => _client.get(_uri(path, query), headers: requestHeaders),
    );

    _check(response);
    _log(response, DateTime.now().difference(started));

    return response;
  }

  Future<http.Response> put(String path, Object body) async {
    final started = DateTime.now();
    final requestHeaders = await _requestHeaders();
    final response = await _send(
      () => _client.put(
        _uri(path),
        headers: {...requestHeaders, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );

    _check(response);
    _log(response, DateTime.now().difference(started));

    return response;
  }

  Future<http.Response> delete(String path) async {
    final started = DateTime.now();
    final requestHeaders = await _requestHeaders();
    final response = await _send(
      () => _client.delete(_uri(path), headers: requestHeaders),
    );

    _check(response);
    _log(response, DateTime.now().difference(started));

    return response;
  }

  Future<http.Response> post(String path, Object body) async {
    final started = DateTime.now();
    final requestHeaders = await _requestHeaders();
    final response = await _send(
      () => _client.post(
        _uri(path),
        headers: {...requestHeaders, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );

    _check(response);
    _log(response, DateTime.now().difference(started));

    return response;
  }

  dynamic decode(http.Response response) => _decode(response);

  Future<Map<String, String>> _requestHeaders() async {
    final token = sendAuth ? await store.readToken() : null;

    return {...headers, if (token != null) 'Authorization': 'Bearer $token'};
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.https(host, path, query);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response response) {
    if (response.statusCode == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }

    if (response.statusCode == 404) {
      throw const NotFoundException();
    }

    if (response.statusCode >= 400 && response.statusCode < 500) {
      throw BadResponseException('HTTP ${response.statusCode}');
    }

    if (response.statusCode >= 500) {
      throw ServerException(response.statusCode);
    }
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  void _log(http.Response response, [Duration? elapsed]) {
    if (!kDebugMode) return;

    final took = elapsed == null ? '' : ' ${elapsed.inMilliseconds}ms';

    log(
      '${response.statusCode} ${response.request?.method} '
      '${response.request?.url}$took',
      name: 'api',
    );
  }
}
