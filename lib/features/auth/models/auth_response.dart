import 'package:g_project/features/auth/models/user_model.dart';

class AuthResponse {
  final bool success;
  final String message;
  final UserModel? user;
  final String? token;
  final Map<String, List<String>>? errors; // 👈 إضافة جديدة

  AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
    this.errors,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: json['data'] != null && json['data']['user'] != null
          ? UserModel.fromJson(json['data']['user'])
          : null,
      token: json['data']?['token'],
      errors: json['errors'] != null
          ? Map<String, List<String>>.from(
          json['errors'].map((key, value) =>
              MapEntry(key, List<String>.from(value))))
          : null,
    );
  }
}
