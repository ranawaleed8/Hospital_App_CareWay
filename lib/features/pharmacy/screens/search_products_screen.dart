import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/models/search_response.dart';
import 'package:g_project/features/pharmacy/providers/pharmacy_providers.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/features/pharmacy/widgets/product_row_widget.dart';

import '../../home/widgets/search_bar_widget.dart';

class SearchProductsScreen extends ConsumerStatefulWidget {
  const SearchProductsScreen({super.key});

  @override
  ConsumerState<SearchProductsScreen> createState() =>
      _SearchProductsScreenState();
}

class _SearchProductsScreenState extends ConsumerState<SearchProductsScreen> {
  final TextEditingController _controller = TextEditingController();

  void _search() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      ref.read(searchQueryProvider.notifier).state = text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(searchResultProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color(0xFF11699C),
        title: Center(
          child: Text(
            'بحث عن دواء بديل',
            style: TextStyle(color: Color(0xFFFFFFFF)),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search Field
            // TextField(
            //   controller: _controller,
            //   decoration: InputDecoration(
            //     hintText: 'اكتب اسم الدواء',
            //     prefixIcon: const Icon(Icons.search),
            //     border: OutlineInputBorder(
            //       borderRadius: BorderRadius.circular(20),
            //     ),
            //   ),
            //   textInputAction: TextInputAction.search,
            //   onSubmitted: (_) => _search(),
            // ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xB611699C), // نفس اللون الأزرق الشفاف
                      blurRadius: 6,
                      offset: Offset(1, 3),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: TextField(
                  textAlign: TextAlign.right,
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'اكتب اسم الدواء',
                    hintStyle: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF11699C),
                      size: 28,
                    ),
                    suffixIcon:
                        _controller.text.isNotEmpty
                            ? IconButton(
                              icon: const Icon(
                                Icons.cancel_sharp,
                                color: Colors.grey,
                              ),
                              onPressed: () {
                                _controller.clear();
                                setState(() {});
                              },
                            )
                            : null,
                    filled: true,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.symmetric(vertical: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(
                        color: Color(0xFF11699C),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Search results
            Expanded(
              child: searchAsync.when(
                data: (result) => _buildResult(result),
                loading: () => const Center(child: CircularProgressIndicator()),
                error:
                    (err, _) => Center(
                      child: Text(
                        err.toString(),
                        style: const TextStyle(color: Colors.black54),
                        textAlign: TextAlign.right,
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(SearchResponseModel response) {
    return ListView(
      children: [
        const Text(
          'الدواء الرئيسي',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => ProductDetailsScreen(productId: response.product.id),
              ),
            );
          },
          child: ProductRowWidget(product: response.product),
        ),
        const SizedBox(height: 20),
        const Text(
          'بدائل الدواء',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          // مهم عشان جوه ListView
          physics: const NeverScrollableScrollPhysics(),
          // يمنع التمرير المتداخل
          itemCount: response.relatedProducts.length,
          itemBuilder: (context, index) {
            final product = response.relatedProducts[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsScreen(productId: product.id),
                  ),
                );
              },
              child: ProductRowWidget(product: product),
            );
          },
          separatorBuilder: (context, index) => const SizedBox(height: 10),
        ),
        SizedBox(height: 10),
      ],
    );
  }
}
