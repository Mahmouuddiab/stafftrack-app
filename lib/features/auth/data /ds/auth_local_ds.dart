import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class AuthLocalDs {
  Future<void> saveToken(String token);
}

class AuthLocalDsImpl implements AuthLocalDs {
  final FlutterSecureStorage _storage;
  const AuthLocalDsImpl(this._storage);

  // Must be the same key DioHelper reads when withAuth is true
  static const tokenKey = 'token';

  @override
  Future<void> saveToken(String token) =>
      _storage.write(key: tokenKey, value: token);
}
