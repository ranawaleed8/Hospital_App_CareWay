import 'dart:io';
import '../service/ocr_service.dart';

class OcrRepository {
  final OcrService _ocrService;
  OcrRepository(this._ocrService);

  Future<List<String>> extractText(File image) async {
    final resultUrl = await _ocrService.uploadImage(image);
    return await _ocrService.getExtractedText(resultUrl);
  }
}
