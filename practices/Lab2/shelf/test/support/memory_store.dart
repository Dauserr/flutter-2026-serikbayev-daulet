import 'package:shelf/core/storage/secure_store.dart';

class MemoryStore extends SecureStore {
  MemoryStore({this.token});

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<void> clear() async {
    token = null;
  }
}
