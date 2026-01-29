import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/shared/providers/api_provider.dart';
import '../models/cart.dart';
import '../repository/cart_repository.dart';
import '../service/cart_service.dart';

// ✅ مزود الخدمة
final cartServiceProvider = Provider<CartService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return CartService(apiService);
});

// ✅ المستودع
final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(ref.read(cartServiceProvider)),
);

// ✅ مزود العربة في الذاكرة (مش بيكلم API كل مرة)
final cartStateProvider = StateProvider<Cart?>((ref) => null);

// ✅ FutureProvider بيعمل تحميل مبدئي مرة واحدة بس
final cartProvider = FutureProvider<Cart>((ref) async {
  final repo = ref.read(cartRepositoryProvider);
  final cart = await repo.fetchCart();
  // نحفظه في الذاكرة كمان
  ref.read(cartStateProvider.notifier).state = cart;
  return cart;
});

// ✅ عمليات على العربة
final cartActionProvider = Provider<CartRepository>((ref) {
  return ref.read(cartRepositoryProvider);
});

// ✅ مزود عدد المنتجات في العربة (يحدث فورًا)
final cartCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartStateProvider);
  return cart?.items.length ?? 0;
});
// مزود بيتتبع هل المستخدم فتح العربة أم لا
final isCartViewedProvider = StateProvider<bool>((ref) => false);
// ✅ عدد المنتجات الجديدة منذ آخر مشاهدة
final newItemsCountProvider = StateProvider<int>((ref) => 0);
