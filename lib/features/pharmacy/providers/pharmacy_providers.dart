// features/pharmacy/providers/pharmacy_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/pharmacy/models/banner.dart';
import 'package:g_project/features/pharmacy/models/category.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/models/search_response.dart';
import 'package:g_project/features/pharmacy/models/subcategory.dart';
import 'package:g_project/features/pharmacy/service/pharmacy_service.dart';
import 'package:g_project/shared/providers/api_provider.dart';
import 'package:g_project/shared/services/api_service.dart';
import 'package:g_project/features/pharmacy/repository/pharmacy_repository.dart';

// Service Provider
final pharmacyServiceProvider = Provider<PharmacyService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return PharmacyService();
});

// Repository Provider
final pharmacyRepositoryProvider = Provider<PharmacyRepository>((ref) {
  final service = ref.read(pharmacyServiceProvider);
  return PharmacyRepository(service: service);
});

// Medicines Provider
final medicinesProvider = FutureProvider<List<Product>>((ref) async {
  return ref.read(pharmacyRepositoryProvider).getMedicines();
});

// Categories Provider
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.read(pharmacyRepositoryProvider).getMainCategories();
});

// SubCategories Provider
final subCategoriesProvider = FutureProvider.family<List<SubCategory>, int>((
  ref,
  categoryId,
) async {
  return ref.read(pharmacyRepositoryProvider).getSubCategories(categoryId);
});

final bannersProvider = FutureProvider<List<BannerModel>>((ref) async {
  final repo = ref.read(pharmacyRepositoryProvider);
  return repo.getBanners();
});

final productDetailsProvider = FutureProvider.family<Product, int>((
  ref,
  productId,
) async {
  return ref.read(pharmacyRepositoryProvider).getProductById(productId);
});

// State لتخزين الـ selectedSubCategoryId
final selectedSubCategoryIdProvider = StateProvider<int?>((ref) => null);

final productsProvider = FutureProvider.family<
  List<Product>,
  ({int categoryId, int? subCategoryId})
>((ref, params) async {
  final repo = ref.read(pharmacyRepositoryProvider);
  return repo.getProducts(
    params.categoryId,
    subCategoryId: params.subCategoryId,
  );
});

class ProductsParams {
  final int categoryId;
  final int? subCategoryId;

  ProductsParams({required this.categoryId, this.subCategoryId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductsParams &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          subCategoryId == other.subCategoryId;

  @override
  int get hashCode => categoryId.hashCode ^ subCategoryId.hashCode;
}

final searchQueryProvider = StateProvider<String>((ref) => '');

// Future providers for search result
final searchResultProvider = FutureProvider<SearchResponseModel>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) throw Exception('ادخل اسم الدواء');
  final repo = ref.watch(pharmacyRepositoryProvider);
  return await repo.searchProductByName(query);
});
