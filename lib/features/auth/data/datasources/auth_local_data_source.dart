import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource(this._storage);

  static const _sessionKey = 'session_phone';

  final FlutterSecureStorage _storage;

  Future<bool> hasPin(String phone) =>
      _storage.containsKey(key: _pinKey(phone));

  Future<void> savePinFlag(String phone) =>
      _storage.write(key: _pinKey(phone), value: 'true');

  Future<bool> hasSession() => _storage.containsKey(key: _sessionKey);

  Future<String?> sessionPhone() => _storage.read(key: _sessionKey);

  Future<void> saveSession(String phone) =>
      _storage.write(key: _sessionKey, value: phone);

  Future<void> clearSession() => _storage.delete(key: _sessionKey);

  String _pinKey(String phone) => 'has_pin_$phone';
}
