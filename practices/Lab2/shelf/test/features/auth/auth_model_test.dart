import 'package:flutter_test/flutter_test.dart';

import 'package:shelf/features/auth/auth_model.dart';

import '../../support/memory_store.dart';

void main() {
  test('login stores a token', () async {
    final store = MemoryStore();
    final model = AuthModel(store);

    await model.login('student@example.com', 'password123');

    expect(model.signedIn, isTrue);
    expect(model.token, isNotNull);
    expect(store.token, model.token);
  });

  test('logout clears the token', () async {
    final store = MemoryStore(token: 'token');
    final model = AuthModel(store, token: 'token');

    await model.logout();

    expect(model.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('expire clears the token for a 401', () async {
    final store = MemoryStore(token: 'token');
    final model = AuthModel(store, token: 'token');

    model.expire();
    await Future<void>.delayed(Duration.zero);

    expect(model.signedIn, isFalse);
    expect(store.token, isNull);
  });
}
