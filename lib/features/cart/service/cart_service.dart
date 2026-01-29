// service/cart_service.dart
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:g_project/shared/services/api_service.dart';
import '../models/cart.dart';

class CartService {
  final ApiService _apiService;

  CartService(this._apiService);

  Future<Cart> getCart() async {
    try {
      final response = await _apiService.get("/cart");
      log("GET CART RESPONSE: ${response.data}");
      if (response.data['success']) {
        return Cart.fromJson(response.data['data']);
      }
      throw Exception(response.data['message']);
    } catch (e, stack) {
      log("Error in getCart: $e", stackTrace: stack);
      rethrow;
    }
  }

  Future<void> addToCart(int medicineId, int quantity) async {
    try {
      final response = await _apiService.post(
        "/cart/add",
        queryParameters: {"medicine_id": medicineId, "quantity": quantity},
      );
      log("ADD TO CART RESPONSE: ${response.data}");
      if (!(response.data['success'])) {
        throw Exception(response.data['message']);
      }
    } catch (e, stack) {
      log("Error in addToCart: $e", stackTrace: stack);
      rethrow;
    }
  }

  Future<void> updateCart(int id, int quantity) async {
    try {
      final response = await _apiService.put(
        "/cart/update/$id",{},
        queryParameters: {"quantity": quantity},
      );
      log("UPDATE CART RESPONSE: ${response.data}");
      if (!(response.data['success'])) {
        throw Exception(response.data['message']);
      }
    } catch (e, stack) {
      log("Error in updateCart: $e", stackTrace: stack);
      rethrow;
    }
  }

  Future<void> removeFromCart(int itemId) async {
    try {
      final response = await _apiService.delete("/cart/remove/$itemId");
      log("REMOVE CART RESPONSE: ${response.data}");
      if (!(response.data['success'])) {
        throw Exception(response.data['message']);
      }
    } catch (e, stack) {
      log("Error in removeFromCart: $e", stackTrace: stack);
      rethrow;
    }
  }

  Future<void> clearCart() async {
    try {
      final response = await _apiService.delete("/cart/clear");
      log("CLEAR CART RESPONSE: ${response.data}");
      if (!(response.data['success'])) {
        throw Exception(response.data['message']);
      }
    } catch (e, stack) {
      log("Error in clearCart: $e", stackTrace: stack);
      rethrow;
    }
  }
}
