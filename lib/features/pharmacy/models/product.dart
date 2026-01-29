class Product {
  final int id;
  final String name;
  final String? description;
  final double price; // أفضل يكون double عشان السعر
  final int quantity; // كمية → int
  final String? activeIngredient;
  final int status; // status → int (1 = active, 0 = inactive...)
  final String? image;

  Product({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
    this.activeIngredient,
    this.status = 1, // default value
    this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: _parsePrice(json['price']), // آمن مع String أو num
      quantity:
          json['quantity'] is int
              ? json['quantity'] as int
              : int.tryParse(json['quantity'].toString()) ?? 0,
      activeIngredient: json['active_ingredient'] as String?,
      status:
          json['status'] is int
              ? json['status'] as int
              : int.tryParse(json['status'].toString()) ?? 0,
      image: json['image'] as String? ?? '',
    );
  }

  // دالة مساعدة لتحويل السعر بأمان
  static double _parsePrice(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '')) ?? 0.0;
    }
    return 0.0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price.toStringAsFixed(2),
      'quantity': quantity,
      'active_ingredient': activeIngredient,
      'status': status,
      'image': image,
    };
  }
}
