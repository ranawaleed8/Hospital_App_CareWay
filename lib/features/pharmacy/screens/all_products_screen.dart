import 'package:flutter/material.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/widgets/product_card_widget.dart';

class AllProductsScreen extends StatefulWidget {
  final List<Product> products;

  const AllProductsScreen({super.key, required this.products});

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen> {
  late List<Product> allProducts;
  late List<Product> filteredProducts;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // اربط الـ allProducts بالـ products اللي جاية من الـ widget
    allProducts = List.from(widget.products);

    // في الأول خلي الـ filteredProducts زيها
    filteredProducts = List.from(allProducts);
  }

  void filterSearch(String query) {
    setState(() {
      filteredProducts =
          allProducts
              .where(
                (product) => product.name.toLowerCase().contains(
                  query.trim().toLowerCase(),
                ),
              )
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                "وصل حديثًا",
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
            Padding(
              padding: const EdgeInsets.all(13),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: const Color(
                        0xFF11699C,
                      ).withOpacity(0.7), // ظل أزرق خفيف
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
                  onChanged: filterSearch,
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
                      color: Color(0xFFE07930),
                    ),
                    suffixIcon:
                        searchController.text.isNotEmpty
                            ? IconButton(
                              icon: const Icon(
                                Icons.cancel,
                                color: Color(0xFFE07930),
                              ),
                              onPressed: () {
                                searchController.clear();
                                filterSearch('');
                              },
                            )
                            : null,
                  ),
                ),
              ),
            ),
            SizedBox(height: 15),
            Expanded(
              child:
                  filteredProducts.isEmpty
                      ? const Center(child: Text("لا توجد منتجات مطابقة"))
                      : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: filteredProducts.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.75,
                              crossAxisSpacing: 0,
                              mainAxisSpacing: 0,
                            ),
                        itemBuilder: (context, index) {
                          return ProductCardWidget(
                            product: filteredProducts[index],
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
