import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:shelf/core/api/api_client.dart';
import 'package:shelf/core/api/api_exception.dart';

import '../support/memory_store.dart';

ApiClient client(
  MockClient mock, {
  String? token,
  void Function()? onUnauthorized,
  bool sendAuth = true,
}) {
  return ApiClient(
    store: MemoryStore(token: token),
    client: mock,
    host: 'example.com',
    onUnauthorized: onUnauthorized,
    sendAuth: sendAuth,
  );
}

void main() {
  test('maps 404 to NotFoundException', () async {
    final api = client(MockClient((_) async => http.Response('{}', 404)));

    await expectLater(api.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('maps 500 to ServerException with the status', () async {
    final api = client(MockClient((_) async => http.Response('down', 503)));

    await expectLater(
      api.get('/x'),
      throwsA(
        isA<ServerException>().having((error) => error.status, 'status', 503),
      ),
    );
  });

  test('maps a socket failure to NoConnectionException', () async {
    final api = client(
      MockClient((_) async {
        throw const SocketException('down');
      }),
    );

    await expectLater(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('maps 401 to UnauthorizedException and calls the gate', () async {
    var expired = false;
    final api = client(
      MockClient((_) async => http.Response('{}', 401)),
      onUnauthorized: () {
        expired = true;
      },
    );

    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(expired, isTrue);
  });

  test('sends the stored bearer token', () async {
    final mock = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer token-1');

      return http.Response('{}', 200);
    });

    await client(mock, token: 'token-1').get('/x');
  });

  test('can opt out of the bearer token for a public mock', () async {
    final mock = MockClient((request) async {
      expect(request.headers.containsKey('Authorization'), isFalse);

      return http.Response('{}', 200);
    });

    await client(mock, token: 'token-1', sendAuth: false).get('/x');
  });

  test('maps invalid JSON to BadResponseException', () async {
    final api = client(MockClient((_) async => http.Response('not json', 200)));
    final response = await api.get('/x');

    expect(() => api.decode(response), throwsA(isA<BadResponseException>()));
  });
}
