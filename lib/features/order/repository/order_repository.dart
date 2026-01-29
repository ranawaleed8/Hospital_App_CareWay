import 'package:g_project/features/order/models/order_response.dart';
import '../models/order_request.dart';
import '../service/order_service.dart';

class OrderRepository {
  final OrderService _service;
  OrderRepository(this._service);

  Future<OrderResponse> submitOrder(OrderRequest request) async {
    if (request.paymentMethod == "cash") {
      final response = await _service.createOrderCash(request);
      return OrderResponse.fromJson(response);
    } else {
      final response = await _service.createOrderVisa(request);
      return OrderResponse.fromJson(response);
    }
  }
}
