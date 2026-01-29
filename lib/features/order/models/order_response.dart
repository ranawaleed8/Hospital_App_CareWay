// models/order_response.dart
class OrderResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  OrderResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return OrderResponse(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: json["data"],
    );
  }
}
