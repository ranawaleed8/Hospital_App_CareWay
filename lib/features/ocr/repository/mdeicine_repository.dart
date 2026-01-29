import 'package:g_project/features/pharmacy/models/product.dart';

import '../service/medicine_service.dart';

class MedicineRepository {
  final MedicineService _service;
  MedicineRepository(this._service);

  Future<List<Product>> getMedicines(List<String> names) async {
    final data = await _service.searchMedicines(names);
    return data.map((e) => Product.fromJson(e)).toList();
  }
}

