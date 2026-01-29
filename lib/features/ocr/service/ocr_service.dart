import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class OcrService {
  final Dio _dio = Dio();
  final String endpoint =
      "https://karen.cognitiveservices.azure.com/vision/v3.2/read/analyze";

  final String? subscriptionKey = dotenv.env['AZURE_VISION_KEY'];

  Future<String> uploadImage(File image) async {
    try {
      final response = await _dio.post(
        endpoint,
        options: Options(
          headers: {
            "Ocp-Apim-Subscription-Key": subscriptionKey,
            "Content-Type": "application/octet-stream",
          },
        ),
        data: image.openRead(),
      );

      return response.headers.value("operation-location")!;
    } catch (e, stackTrace) {
      log("Error: $e, $stackTrace");
      throw Exception("❌ OCR failed , $e ., $stackTrace");
    }
  }

  Future<List<String>> getExtractedText(String resultUrl) async {
    while (true) {
      final response = await _dio.get(
        resultUrl,
        options: Options(
          headers: {"Ocp-Apim-Subscription-Key": subscriptionKey},
        ),
      );

      final data = response.data;

      if (data["status"] == "succeeded") {
        final readResults = data["analyzeResult"]["readResults"] as List;
        final lines =
            readResults
                .expand(
                  (page) => (page["lines"] as List).map<String>(
                    (line) => line["text"] as String,
                  ),
                )
                .toList();

        log("✅ OCR Lines: $lines");
        return lines;
      } else if (data["status"] == "failed") {
        throw Exception("❌ OCR failed");
      }

      await Future.delayed(const Duration(seconds: 1));
    }
  }
}
