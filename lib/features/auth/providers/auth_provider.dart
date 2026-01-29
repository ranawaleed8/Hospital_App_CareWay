import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/auth/models/auth_response.dart';
import 'package:g_project/features/auth/repository/auth_repository.dart';
import 'package:g_project/features/auth/service/auth_service.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:g_project/shared/providers/api_provider.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return AuthService(apiService);
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.read(authServiceProvider),
    ref.read(storageServiceProvider),
  ),
);

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AuthResponse?>>(
      (ref) => AuthNotifier(ref.read(authRepositoryProvider)),
    );

class AuthNotifier extends StateNotifier<AsyncValue<AuthResponse?>> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(const AsyncValue.data(null));

  Future<void> register(Map<String, dynamic> body) async {
    state = const AsyncValue.loading();
    try {
      final res = await _repo.register(body);
      state = AsyncValue.data(res);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> login(String email, String pass, String fcmToken) async {
    state = const AsyncValue.loading();
    try {
      final res = await _repo.login(email, pass, fcmToken);
      state = AsyncValue.data(res);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> forgotPassword(String email) async {
    state = const AsyncValue.loading();
    try {
      final res = await _repo.forgotPassword(email);
      state = AsyncValue.data(res);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> validateOtp(String email, String otp) async {
    state = const AsyncValue.loading();
    try {
      final res = await _repo.validateOtp(email, otp);
      state = AsyncValue.data(res);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> resetPassword(
    String email,
    String pass,
    String confirm,
    String otp,
  ) async {
    state = const AsyncValue.loading();
    try {
      final res = await _repo.resetPassword(email, pass, confirm, otp);
      state = AsyncValue.data(res);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
