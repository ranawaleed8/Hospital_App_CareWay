import 'package:dio/dio.dart';
import 'package:g_project/core/api_constants.dart';
import 'package:g_project/features/auth/models/auth_response.dart';
import 'package:g_project/shared/services/api_service.dart';

class AuthService {
  final ApiService apiService;
  AuthService(this.apiService);

  Future<AuthResponse> register(Map<String, dynamic> body) async {
    try {
      final response = await apiService.post(ApiConstants.register, data: body);
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> login(
    String email,
    String password,
    String fcmToken,
  ) async {
    try {
      final response = await apiService.post(
        ApiConstants.login,
        queryParameters: {
          "email": email,
          "password": password,
          'fcm_token': fcmToken,
        },
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> logout() async {
    try {
      final response = await apiService.post(ApiConstants.logout);
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> forgotPassword(String email) async {
    try {
      final response = await apiService.post(
        ApiConstants.forgotPassword,
        queryParameters: {"email": email},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> validateOtp(String email, String otp) async {
    try {
      final response = await apiService.post(
        ApiConstants.validateOtp,
        queryParameters: {"email": email, "otp": otp},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> resetPassword(
    String email,
    String password,
    String confirm,
    String otp,
  ) async {
    try {
      final response = await apiService.post(
        ApiConstants.resetPassword,
        queryParameters: {
          "email": email,
          "password": password,
          "password_confirmation": confirm,
          "otp": otp,
        },
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.response != null && e.response?.data != null) {
      final data = e.response?.data;
      return Exception(data['message'] ?? "Unknown error");
    }
    return Exception(e.message ?? "Network Error");
  }
}
