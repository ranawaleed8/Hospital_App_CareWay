import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Keys
  static const _kEmail = 'user_email';
  static const _kPassword = 'user_password';
  static const _kToken = 'auth_token';
  static const _kBiometricEnabled = 'biometric_enabled';

  // Setters
  static Future<void> setEmail(String email) =>
      _storage.write(key: _kEmail, value: email);

  static Future<void> setPassword(String password) =>
      _storage.write(key: _kPassword, value: password);

  static Future<void> setToken(String token) =>
      _storage.write(key: _kToken, value: token);

  static Future<void> setBiometricEnabled(bool enabled) =>
      _storage.write(key: _kBiometricEnabled, value: enabled ? '1' : '0');

  // Getters
  static Future<String?> getEmail() => _storage.read(key: _kEmail);
  static Future<String?> getPassword() => _storage.read(key: _kPassword);
  static Future<String?> getToken() => _storage.read(key: _kToken);
  static Future<bool> isBiometricEnabled() async {
    final v = await _storage.read(key: _kBiometricEnabled);
    return v == '1';
  }

  // Remove
  static Future<void> clearCredentials() async {
    await _storage.delete(key: _kEmail);
    await _storage.delete(key: _kPassword);
  }

  static Future<void> disableBiometric() async {
    await _storage.delete(key: _kBiometricEnabled);
  }
}
