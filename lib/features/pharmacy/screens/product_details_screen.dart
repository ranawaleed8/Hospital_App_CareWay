import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/cart/providers/cart_provider.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/providers/pharmacy_providers.dart';
import 'package:g_project/features/cart/screens/cart_screen.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final int productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int quantity = 1;
  int newItemCount = 0;
  bool _isBadgeVisible = false;
  int? existingCartItemId;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailsProvider(widget.productId));

    return productAsync.when(
      data: (product) {
        final available = product.quantity > 0;

        final hasDiscount = false; // لو عندك discount في الموديل ممكن تزودها

        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppImages.backgroundImage),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.rtl,
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 5,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF11699C),
                                    shape: BoxShape.circle,
                                  ),
                                  child: _buildCartIcon(),
                                ),
                                IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: Color(0xFF11699C),
                                    size: 30,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 170,
                              width: 170,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(
                                  product.image ?? '',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF11699C),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            hasDiscount
                                ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${product.price} جنيه',
                                      style: const TextStyle(
                                        decoration: TextDecoration.lineThrough,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      '100 جنيه', // مثال خصم
                                      style: TextStyle(
                                        color: Color(0xFFF5AD47),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                )
                                : Text(
                                  '${product.price} جنيه',
                                  style: const TextStyle(
                                    color: Color(0xFFE07930),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                            const SizedBox(height: 10),
                            Text(
                              available ? 'متوفر' : 'غير متوفر',
                              style: TextStyle(
                                color: available ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDAEFFF),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                product.description ??
                                    'لا يوجد وصف متاح لهذا المنتج.',
                                style: const TextStyle(fontSize: 15),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'الكمية:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF11699C),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  onPressed:
                                      quantity > 1
                                          ? () => setState(() => quantity--)
                                          : null,
                                  icon: const Icon(
                                    Icons.remove_circle,
                                    color: Color(0xFF11699C),
                                    size: 28,
                                  ),
                                ),
                                Text(
                                  '$quantity',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    color: Color(0xFFE07930),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => setState(() => quantity++),
                                  icon: const Icon(
                                    Icons.add_circle,
                                    color: Color(0xFF11699C),
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () async {
                                try {
                                  // التحقق من توافر المنتج
                                  final available = product.quantity > 0;
                                  if (!available) {
                                    Fluttertoast.showToast(
                                      msg: "المنتج غير متوافر حالياً ❌",
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.TOP,
                                      backgroundColor: Colors.red.shade700,
                                      textColor: Colors.white,
                                      fontSize: 16.0,
                                    );
                                    return;
                                  }

                                  // قراءة السلة الحالية
                                  final currentCart =
                                      ref.read(cartProvider).value;

                                  // التحقق إن المنتج مضاف بالفعل
                                  final isInCart =
                                      currentCart != null &&
                                      currentCart.items.any(
                                        (item) => item.medicineId == product.id,
                                      );

                                  if (isInCart) {
                                    Fluttertoast.showToast(
                                      msg: "المنتج مضاف بالفعل إلى العربة 🛒",
                                      toastLength: Toast.LENGTH_SHORT,
                                      gravity: ToastGravity.TOP,
                                      backgroundColor: Colors.orange.shade600,
                                      textColor: Colors.white,
                                      fontSize: 16.0,
                                    );
                                    return;
                                  }

                                  // إضافة المنتج
                                  await ref
                                      .read(cartActionProvider)
                                      .addItem(product.id, 1);

                                  // ✅ تحديث فوري لمزودات السلة بعد الإضافة
                                  await ref.refresh(cartProvider.future);
                                  ref.invalidate(cartCountProvider);
                                  // ✅ إعادة تفعيل ظهور الإشعار
                                  // ✅ إعادة تفعيل الإشعار + زيادة عدد الجديد فقط
                                  ref
                                      .read(isCartViewedProvider.notifier)
                                      .state = false;
                                  ref
                                      .read(newItemsCountProvider.notifier)
                                      .state++;

                                  Fluttertoast.showToast(
                                    msg:
                                        "تمت إضافة ${product.name} إلى العربة ✅",
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.TOP,
                                    backgroundColor: Colors.green.shade600,
                                    textColor: Colors.white,
                                    fontSize: 16.0,
                                  );
                                  setState(() {
                                    newItemCount++;
                                    _isBadgeVisible = true;
                                  });
                                } catch (e) {
                                  Fluttertoast.showToast(
                                    msg: "فشل في الإضافة: $e",
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.TOP,
                                    backgroundColor: Colors.red.shade700,
                                    textColor: Colors.white,
                                    fontSize: 16.0,
                                  );
                                }
                              },
                              icon: const Icon(
                                Icons.shopping_cart,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'أضف إلى العربة',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF11699C),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 25,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 6,
                              ),
                            ),

                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading:
          () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(body: Center(child: Text('حدث خطأ: $err'))),
    );
  }

  Widget _buildCartIcon() {
    return GestureDetector(
      onTap: () async {
        // عند الفتح نخلي الحالة "تمت المشاهدة"
        ref.read(isCartViewedProvider.notifier).state = true;
        // تصفير عدد المنتجات الجديدة عند فتح العربة
        ref.read(newItemsCountProvider.notifier).state = 0;

        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        );

        // لما ترجعي من العربة، ممكن ترجعي الحالة لو حبيتي
        // ref.read(isCartViewedProvider.notifier).state = false;
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFF11699C),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_cart,
              color: Colors.white,
              size: 22,
            ),
          ),
          Positioned(
            right: 0,
            top: -2,
            child: Consumer(
              builder: (context, ref, _) {
                final newCount = ref.watch(newItemsCountProvider);
                final isViewed = ref.watch(isCartViewedProvider);

                if (isViewed || newCount == 0) {
                  return const SizedBox.shrink();
                }

                return Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "$newCount",
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
