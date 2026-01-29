// features/pharmacy/repository/pharmacy_repository.dart
import 'package:g_project/features/pharmacy/models/banner.dart';
import 'package:g_project/features/pharmacy/models/category.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/models/search_response.dart';
import 'package:g_project/features/pharmacy/models/subcategory.dart';
import 'package:g_project/features/pharmacy/service/pharmacy_service.dart';


class PharmacyRepository {
  final PharmacyService service;

  PharmacyRepository({required this.service});

  Future<List<Product>> getMedicines() async {
    final data = await service.getMedicines();
    return data.map((e) => Product.fromJson(e)).toList();
  }

  Future<List<Category>> getMainCategories() async {
    final data = await service.getMainCategories();
    return data.map((e) => Category.fromJson(e)).toList();
  }

  Future<List<SubCategory>> getSubCategories(int categoryId) async {
    final data = await service.getSubCategories(categoryId);
    return data.map((e) => SubCategory.fromJson(e)).toList();
  }


  Future<List<Product>> getProducts(int categoryId, {int? subCategoryId}) async {
    final data = await service.getProducts(categoryId, subCategoryId: subCategoryId);
    return data.map((e) => Product.fromJson(e)).toList();
  }
  Future<Product> getProductById(int productId) async {
    final data = await service.getProductById(productId);
    return Product.fromJson(data);
  }
  Future<List<BannerModel>> getBanners() async {
    final data = await service.getBanners();
    return data.map((json) => BannerModel.fromJson(json)).toList();
  }

  Future<SearchResponseModel> searchProductByName(String name) async {
    final data = await service.searchProductByName(name);
    return SearchResponseModel.fromJson(data);
  }
}
