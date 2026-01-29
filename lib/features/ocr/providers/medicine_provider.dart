import 'package:g_project/features/ocr/repository/mdeicine_repository.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:riverpod/riverpod.dart';
import '../service/medicine_service.dart';

final medicineRepositoryProvider = Provider((ref) => MedicineRepository(MedicineService()));

final medicineProvider = FutureProvider.family<List<Product>, List<String>>((ref, names) async {
  final repo = ref.read(medicineRepositoryProvider);
  return await repo.getMedicines(names);
});
