import 'dart:convert';
import 'package:http/http.dart' as http;

class PharmacyService {
  // قاعدة الـ URL عشان نكررها مرة واحدة فقط
  static const String baseUrl = 'http://back.stoneempireegypt.com';

  Future<List<Map<String, dynamic>>> getMedicines() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/medicines'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(body['data']);
      } else {
        throw Exception('Failed to load medicines: ${response.statusCode}');
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getMainCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/categories/main'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(body['data']);
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getSubCategories(int categoryId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/categories/$categoryId/subcategories'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(body['data']);
      } else {
        throw Exception('Failed to load subcategories: ${response.statusCode}');
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getProducts(
    int categoryId, {
    int? subCategoryId,
  }) async {
    try {
      final uri = Uri.parse(
        '$baseUrl/api/categories/$categoryId/products',
      ).replace(
        queryParameters:
            subCategoryId != null
                ? {'subcategory_id': subCategoryId.toString()}
                : null,
      );

      final response = await http.get(uri);

      print("🔵 Full API Response: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final products = body['data'];
        print("🟢 Extracted products count: ${products.length}");
        return List<Map<String, dynamic>>.from(products);
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      print("🔴 Error: $e");
      throw _handleError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getBanners() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/api/banners'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(body['data']);
      } else {
        throw Exception('Failed to load banners: ${response.statusCode}');
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getProductById(int productId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/medicines/$productId'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return Map<String, dynamic>.from(body['data']);
      } else {
        throw Exception('Failed to load product: ${response.statusCode}');
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> searchProductByName(String name) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/products/by-name?name=$name'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body['status'] == true) {
          return body;
        } else {
          throw Exception(body['message'] ?? 'حدث خطأ في البحث');
        }
      } else {
        throw Exception('Search failed: ${response.statusCode}');
      }
    } catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(dynamic error) {
    if (error is Exception) {
      return error;
    }
    return Exception('Network Error: $error');
  }
}
