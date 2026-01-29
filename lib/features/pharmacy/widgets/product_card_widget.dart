import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/cart/providers/cart_provider.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/shared/services/toast_manager.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ProductCardWidget extends ConsumerWidget {
  final Product product;

  const ProductCardWidget({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasDiscount = false;
    final available = product.quantity > 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(productId: product.id),
          ),
        );
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF11699C).withOpacity(0.7),
              blurRadius: 3,
              spreadRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: SizedBox(
                  height: 80,
                  child:
                      product.image!.startsWith('http')
                          ? Image.network(
                            product.image!,
                            fit: BoxFit.contain,
                            width: double.infinity,
                          )
                          : Image.asset(
                            product.image ?? '',
                            fit: BoxFit.contain,
                            width: double.infinity,
                          ),
                ),
              ),

              const SizedBox(height: 8),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 4),

              Text(
                available ? "متوفر" : "غير متوفر",
                style: TextStyle(
                  color: available ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  SizedBox(width: 5),
                  Text(
                    "${product.quantity} جنيه",
                    style: const TextStyle(
                      color: Color(0xFFE07930),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  if (available)
                    CircleAvatar(
                      backgroundColor: Color(0xFF11699C),
                      child: IconButton(
                        icon: const Icon(Icons.add_shopping_cart_rounded),
                        color: Colors.white,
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
                            final currentCart = ref.read(cartProvider).value;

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
                            // ✅ إعادة تفعيل الإشعار + زيادة عدد الجديد فقط
                            ref.read(isCartViewedProvider.notifier).state =
                                false;
                            ref.read(newItemsCountProvider.notifier).state++;

                            Fluttertoast.showToast(
                              msg: "تمت إضافة ${product.name} إلى العربة ✅",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.TOP,
                              backgroundColor: Colors.green.shade600,
                              textColor: Colors.white,
                              fontSize: 16.0,
                            );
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
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
