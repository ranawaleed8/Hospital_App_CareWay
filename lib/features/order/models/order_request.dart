import 'package:g_project/features/order/models/order_item.dart';

class OrderRequest {
  final String? paymobOrderId;
  final String? paymentStatus;
  final String paymentMethod;
  final double totalPrice;
  final double latitude;
  final double longitude;
  final Map<String, dynamic> userInfo;
  final List<OrderItem> items;

  OrderRequest({
    this.paymobOrderId,
    this.paymentStatus,
    required this.paymentMethod,
    required this.totalPrice,
    required this.latitude,
    required this.longitude,
    required this.userInfo,
    required this.items,
  });

  factory OrderRequest.fromJson(Map<String, dynamic> json) {
    return OrderRequest(
      paymobOrderId: json['paymobOrderId'],
      paymentStatus: json['payment_status'],
      paymentMethod: json['paymentMethod'],
      totalPrice: json['totalPrice'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      userInfo: json['userInfo'],
      items: List<OrderItem>.from(json['items'].map((x) => OrderItem.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymobOrderId': paymobOrderId,
      'payment_status': paymentStatus,
      'paymentMethod': paymentMethod,
      'totalPrice': totalPrice,
      'latitude': latitude,
      'longitude': longitude,
      'userInfo': userInfo,
      'items': List<dynamic>.from(items.map((x) => x.toJson())),
    };
  }

  OrderRequest copyWith({
    String? paymobOrderId,
    String? paymentStatus,
    String? paymentMethod,
    double? totalPrice,
    double? latitude,
    double? longitude,
    Map<String, dynamic>? userInfo,
    List<OrderItem>? items,
  }) {
    return OrderRequest(
      paymobOrderId: paymobOrderId ?? this.paymobOrderId,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      totalPrice: totalPrice ?? this.totalPrice,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      userInfo: userInfo ?? this.userInfo,
      items: items ?? this.items,
    );
  }
}
