import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/shared/providers/api_provider.dart';
import '../models/order_request.dart';
import '../repository/order_repository.dart';
import '../service/order_service.dart';

// Service
final orderServiceProvider = Provider(
      (ref) => OrderService(ref.read(apiServiceProvider)),
);

// Repository
final orderRepositoryProvider = Provider(
      (ref) => OrderRepository(ref.read(orderServiceProvider)),
);

final orderProvider = StateNotifierProvider<OrderNotifier, AsyncValue<Map<String, dynamic>>>(
      (ref) => OrderNotifier(ref.read(orderRepositoryProvider)),
);

class OrderNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  final OrderRepository _repo;

  OrderNotifier(this._repo) : super(const AsyncData({}));

  Future<Map<String, dynamic>> submitOrder(OrderRequest request) async {
    state = const AsyncLoading();
    try {
      final response = await _repo.submitOrder(request);

      if (response.success) {
        final data = response.data ?? {};
        state = AsyncData(data);
        return data; // ✅ رجّع البيانات
      } else {
        state = AsyncError(response.message, StackTrace.current);
        throw Exception(response.message); // ✅ ارمي exception
      }
    } catch (e, st) {
      state = AsyncError(e, st);
      throw e; // ✅ خليه يرمي error علشان تقدر تمسكه
    }
  }
}
