import 'package:dio/dio.dart';
import 'package:g_project/shared/services/api_service.dart';
import '../models/order_request.dart';

class OrderService {
final ApiService _apiService;
OrderService(this._apiService);

  Future<Map<String, dynamic>> createOrderCash(OrderRequest request,) async {
    final response = await _apiService.post(
      "order/cash",
      data: request.toJson(),
    );

    return response.data;
  }

  Future<Map<String, dynamic>> createOrderVisa(OrderRequest request,) async {
    final response = await _apiService.post(
      "order/card",
      data: request.toJson(),
    );
    return response.data;
  }
}
