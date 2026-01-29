// Package imports:
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:g_project/core/api_constants.dart';

import '../services/api_service.dart';

// Project imports:
const storage = FlutterSecureStorage();

// Dio providers with Interceptor
final dioProvider = Provider<Dio>((ref) {


  final dio = Dio(BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    headers: {
      'Accept': 'application/json',
    },
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 60),
  ));

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: 'auth_token') ?? '';

        options.headers['Accept'] = 'application/json';

        if (token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        print("Final Request headers: ${options.headers}");
        return handler.next(options);
      },
    ),
  );

  return dio;
});

// API service providers
final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio, ref);
});
