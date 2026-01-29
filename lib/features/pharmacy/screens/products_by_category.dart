// features/pharmacy/screens/products_by_category.dart

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/models/subcategory.dart';
import 'package:g_project/features/pharmacy/providers/pharmacy_providers.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/features/pharmacy/widgets/product_row_widget.dart';
import 'package:debounce_throttle/debounce_throttle.dart';

class ProductsByCategory extends ConsumerStatefulWidget {
  final String categoryName;
  final int categoryId;

  const ProductsByCategory({
    super.key,
    required this.categoryName,
    required this.categoryId,
  });

  @override
  ConsumerState<ProductsByCategory> createState() => _ProductsByCategoryState();
}

class _ProductsByCategoryState extends ConsumerState<ProductsByCategory> {
  final TextEditingController searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(
    const Duration(milliseconds: 500),
    initialValue: '',
  );
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    // Delay state modification to after build
    Future.microtask(() {
      ref.read(selectedSubCategoryIdProvider.notifier).state = null;
    });

    searchController.addListener(() {
      _searchDebouncer.value = searchController.text;
    });

    _searchDebouncer.values.listen((query) {
      setState(() {
        _searchQuery = query.trim();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    _searchDebouncer.cancel();
    super.dispose();
  }

  bool _searchMatch(Product product) {
    return _searchQuery.isEmpty ||
        product.name.toLowerCase().contains(_searchQuery.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final subCategoriesAsync = ref.watch(
      subCategoriesProvider(widget.categoryId),
    );
    final selectedSubCategoryId = ref.watch(selectedSubCategoryIdProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.cancel_sharp,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
            Center(
              child: Text(
                widget.categoryName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF11699C),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Search field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF727272).withOpacity(0.7),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextFormField(
                  controller: searchController,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: "ابحث هنا ......",
                    hintStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.grey,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF11699C),
                    ),
                    suffixIcon:
                        searchController.text.isNotEmpty
                            ? IconButton(
                              icon: const Icon(
                                Icons.cancel,
                                color: Color(0xFF11699C),
                              ),
                              onPressed: () {
                                searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                            : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // SubCategories Tabs
            SizedBox(
              height: 45,
              child: subCategoriesAsync.when(
                data: (subCategories) {
                  final allTabs = [
                    SubCategory(id: -1, name: "الكل"),
                    ...subCategories,
                  ];

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: allTabs.length,
                    itemBuilder: (context, index) {
                      final sub = allTabs[index];
                      final isSelected =
                          selectedSubCategoryId == sub.id ||
                          (selectedSubCategoryId == null && sub.id == -1);

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isSelected
                                    ? const Color(0xFF11699C)
                                    : Colors.white,
                            foregroundColor:
                                isSelected ? Colors.white : Color(0xFF11699C),
                            side: const BorderSide(color: Color(0xFF11699C)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {
                            ref
                                .read(selectedSubCategoryIdProvider.notifier)
                                .state = sub.id == -1 ? null : sub.id;
                          },
                          child: Text(
                            sub.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error:
                    (err, _) =>
                        Center(child: Text("خطأ في تحميل التصنيفات: $err")),
              ),
            ),
            const SizedBox(height: 20),

            // Products List - This is the main fix
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final productsAsyncValue = ref.watch(
                    productsProvider((
                      categoryId: widget.categoryId,
                      subCategoryId: selectedSubCategoryId,
                    )),
                  );

                  return productsAsyncValue.when(
                    data: (products) {
                      final filtered = products.where(_searchMatch).toList();

                      if (filtered.isEmpty) {
                        return Center(
                          child: Text(
                            _searchQuery.isNotEmpty
                                ? "لا توجد نتائج للبحث"
                                : "لا توجد منتجات",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => ProductDetailsScreen(
                                        productId: filtered[index].id,
                                      ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: ProductRowWidget(product: filtered[index]),
                            ),
                          );
                        },
                      );
                    },
                    loading:
                        () => const Center(child: CircularProgressIndicator()),
                    error: (err, st) {
                      log(st.toString());
                      return Center(
                        child: Text(
                          "خطأ في تحميل المنتجات: $err",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
