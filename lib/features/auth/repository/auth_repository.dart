import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:g_project/features/auth/service/storage_service.dart';

import '../models/auth_response.dart';
import '../service/auth_service.dart';

class AuthRepository {
  final AuthService _service;
  final StorageService _storage;

  AuthRepository(this._service, this._storage);

  /// 🔥 Get FCM Token
  Future<String?> getFcmToken() async {
    return await FirebaseMessaging.instance.getToken();
  }

  Future<AuthResponse> login(
    String email,
    String password,
    String fcmToken,
  ) async {
    final res = await _service.login(email, password, fcmToken);
    if (res.success && res.token != null && res.user != null) {
      await _storage.saveToken(res.token!);
      await _storage.saveUser(jsonEncode(res.user!.toJson()));
    }
    return res;
  }

  Future<AuthResponse> register(Map<String, dynamic> body) async {
    final res = await _service.register(body);
    if (res.success && res.token != null && res.user != null) {
      await _storage.saveToken(res.token!);
      await _storage.saveUser(jsonEncode(res.user!.toJson()));
    }
    return res;
  }

  Future<void> logout() async {
    final token = await _storage.getToken();
    if (token != null) {
      await _service.logout();
    }
    await _storage.clearSession();
  }

  Future<String?> getToken() => _storage.getToken();

  Future<String?> getUserJson() => _storage.getUser();
  Future<AuthResponse> forgotPassword(String email) =>
      _service.forgotPassword(email);

  Future<AuthResponse> validateOtp(String email, String otp) =>
      _service.validateOtp(email, otp);

  Future<AuthResponse> resetPassword(
    String email,
    String pass,
    String confirm,
    String otp,
  ) => _service.resetPassword(email, pass, confirm, otp);
}
