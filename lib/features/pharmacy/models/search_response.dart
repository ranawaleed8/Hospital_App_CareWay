import 'package:g_project/features/pharmacy/models/product.dart';


class SearchResponseModel {
  final bool status;
  final String message;
  final Product product;
  final List<Product> relatedProducts;

  SearchResponseModel({
    required this.status,
    required this.message,
    required this.product,
    required this.relatedProducts,
  });

  factory SearchResponseModel.fromJson(Map<String, dynamic> json) {
    return SearchResponseModel(
      status: json['status'],
      message: json['message'],
      product: Product.fromJson(json['product']),
      relatedProducts: (json['related_products'] as List)
          .map((e) => Product.fromJson(e))
          .toList(),
    );
  }
}
