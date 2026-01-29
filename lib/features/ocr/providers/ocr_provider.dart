import 'dart:io';
import 'package:riverpod/riverpod.dart';
import '../repository/ocr_repository.dart';
import '../service/ocr_service.dart';

final ocrRepositoryProvider = Provider((ref) => OcrRepository(OcrService()));

final ocrProvider =
FutureProvider.autoDispose.family<List<String>, File>((ref, image) async {
  final repo = ref.read(ocrRepositoryProvider);
  return await repo.extractText(image);
});
