import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class NotificationApiService {
  static const String baseUrl = 'http://back.stoneempireegypt.com/api';
  static const storage = FlutterSecureStorage();

  static Future<String?> _getToken() async {
    return await storage.read(key: 'auth_token');
  }

  static Future<Map<String, String>> get _headers async {
    final token = await _getToken();
    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  static Future<Map<String, dynamic>> getNotifications() async {
    final response = await http.get(
      Uri.parse('$baseUrl/notifications'),
      headers: await _headers,
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else if (response.statusCode == 401) {
      throw Exception('انتهت صلاحية الجلسة');
    } else {
      throw Exception('فشل تحميل الإشعارات');
    }
  }

  static Future<void> markAsRead(String id) async {
    await http.post(
      Uri.parse('$baseUrl/notifications/mark-as-read/$id'),
      headers: await _headers,
    );
  }
}
