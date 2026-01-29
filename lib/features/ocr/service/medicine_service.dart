import 'package:dio/dio.dart';

class MedicineService {
  final Dio _dio = Dio();
  final String baseUrl = "http://back.stoneempireegypt.com/api";

  Future<List<dynamic>> searchMedicines(List<String> names) async {
    final response = await _dio.post(
      "$baseUrl/search-medicines",
      options: Options(headers: {"Accept": "application/json"}),
      data: {"names": names},
    );

    if (response.data["status"] == true) {
      return response.data["data"] as List<dynamic>;
    } else {
      throw Exception("No medicines found");
    }
  }
}
