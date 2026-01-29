// repository/cart_repository.dart
import '../models/cart.dart';
import '../service/cart_service.dart';

class CartRepository {
  final CartService service;

  CartRepository(this.service);

  Future<Cart> fetchCart() => service.getCart();

  Future<void> addItem(int medicineId, int quantity) =>
      service.addToCart(medicineId, quantity);

  Future<void> updateItem(int id, int quantity) =>
      service.updateCart(id, quantity);

  Future<void> removeItem(int itemId) => service.removeFromCart(itemId);

  Future<void> clear() => service.clearCart();
}
