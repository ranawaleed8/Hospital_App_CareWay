
// models/cart.dart
import 'cart_item.dart';

class Cart {
  final int cartId;
  final List<CartItem> items;
  final double total;

  Cart({
    required this.cartId,
    required this.items,
    required this.total,
  });

  factory Cart.fromJson(Map<String, dynamic> json) {
    return Cart(
      cartId: int.parse(json['cart_id'].toString()),
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      total: double.parse(json['total'].toString()),
    );
  }
}
