// models/cart_item.dart
class CartItem {
  final int id;
  final int medicineId;
  final String name;
  final int quantity;
  final double price;
  final double totalPrice;
  final String mainImageUrl;

  CartItem({
    required this.id,
    required this.medicineId,
    required this.name,
    required this.quantity,
    required this.price,
    required this.totalPrice,
    required this.mainImageUrl,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: int.parse(json['id'].toString()),
      medicineId: int.parse(json['medicine_id'].toString()),
      name: json['name'] ?? '',
      quantity: int.parse(json['quantity'].toString()),
      price: double.parse(json['price'].toString()),
      totalPrice: double.parse(json['total_price'].toString()),
      mainImageUrl: json['main_image_url'] ?? '',
    );
  }
}
