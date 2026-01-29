// screens/cart_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/cart/providers/cart_provider.dart';
import 'package:g_project/features/order/models/order_item.dart';
import 'package:g_project/features/order/screens/checkout_screen.dart';
import 'package:g_project/features/pharmacy/screens/product_details_screen.dart';
import 'package:g_project/shared/services/toast_manager.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.cancel_sharp,
            color: Color(0xFF11699C),
            size: 25,
          ),
        ),
        title: const Text(
          'العربة',
          style: TextStyle(
            color: Color(0xFF11699C),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          cartAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error:
                (e, _) => const Center(
                  child: Text(
                    "لا توجد منتجات في العربة",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
            data: (cart) {
              if (cart.items.isEmpty) {
                return const Center(
                  child: Text(
                    "لا توجد منتجات في العربة",
                    style: TextStyle(fontSize: 18),
                  ),
                );
              }

              return Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: [
                    SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF11699C).withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Text(
                        "💡 اسحب المنتج لليمين لحذفه",
                        style: TextStyle(color: Colors.black, fontSize: 14),
                      ),
                    ),
                    SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: cart.items.length,
                        itemBuilder: (context, index) {
                          final item = cart.items[index];
                          int quantity =
                              int.tryParse(item.quantity.toString()) ?? 1;

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 5,
                            ),
                            child: Dismissible(
                              key: ValueKey(item.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              confirmDismiss: (_) async {
                                try {
                                  await ref
                                      .read(cartActionProvider)
                                      .removeItem(item.id);
                                  ref.invalidate(cartProvider);
                                  ref.invalidate(cartCountProvider);

                                  ToastManager.showSuccess("✅ تم حذف المنتج");
                                  return true; // ✅ يسمح بحذف العنصر من الـ UI
                                } catch (e) {
                                  ToastManager.showError(e.toString());
                                  return false; // ❌ مايحذفش من UI
                                }
                              },
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => ProductDetailsScreen(
                                            productId: item.medicineId,
                                          ),
                                    ),
                                  );
                                },
                                child: Card(
                                  color: Colors.white,
                                  elevation: 9,
                                  margin: EdgeInsets.zero,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(0.0),
                                          child: Row(
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadius.only(
                                                  topRight: Radius.circular(10),
                                                  bottomRight: Radius.circular(
                                                    10,
                                                  ),
                                                ),
                                                child: Image.network(
                                                  item.mainImageUrl,
                                                  width: 80,
                                                  height: 100,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                flex: 5,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.name,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    Text(" ${item.price} جنيه"),
                                                  ],
                                                ),
                                              ),

                                              Row(
                                                children: [
                                                  IconButton(
                                                    padding: EdgeInsets.zero,
                                                    icon: const Icon(
                                                      Icons.remove_circle,
                                                      color: Color(0xFF11699C),
                                                      size: 28,
                                                    ),
                                                    onPressed:
                                                        quantity > 1
                                                            ? () async {
                                                              final newQty =
                                                                  quantity - 1;
                                                              try {
                                                                await ref
                                                                    .read(
                                                                      cartActionProvider,
                                                                    )
                                                                    .updateItem(
                                                                      item.id,
                                                                      newQty,
                                                                    );
                                                                ref.invalidate(
                                                                  cartProvider,
                                                                );
                                                                ref.invalidate(
                                                                  cartCountProvider,
                                                                );

                                                                ToastManager.showSuccess(
                                                                  "✅ تم تحديث العدد",
                                                                );
                                                              } catch (e) {
                                                                ToastManager.showWarning(
                                                                  e.toString(),
                                                                );
                                                              }
                                                            }
                                                            : null,
                                                  ),
                                                  Text(
                                                    "${item.quantity}",
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFFDD8330),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    padding: EdgeInsets.zero,
                                                    icon: const Icon(
                                                      Icons.add_circle,
                                                      color: Color(0xFF11699C),
                                                      size: 28,
                                                    ),
                                                    onPressed: () async {
                                                      final newQty =
                                                          quantity + 1;
                                                      try {
                                                        await ref
                                                            .read(
                                                              cartActionProvider,
                                                            )
                                                            .updateItem(
                                                              item.id,
                                                              newQty,
                                                            );
                                                        ref.invalidate(
                                                          cartProvider,
                                                        );
                                                        ref.invalidate(
                                                          cartCountProvider,
                                                        );

                                                        ToastManager.showSuccess(
                                                          "✅ تم تحديث العدد",
                                                        );
                                                      } catch (e) {
                                                        ToastManager.showWarning(
                                                          e.toString(),
                                                        );
                                                      }
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          // 🔹 إجمالي السعر داخل Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.9),
                                  spreadRadius: 2,
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "الإجمالي:",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF11699C),
                                  ),
                                ),
                                Text(
                                  "${cart.total.toStringAsFixed(2)} جنيه",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFDD8330),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // 🔹 الأزرار
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(
                                    Icons.delete_forever,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    "مسح العربة",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade50,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder:
                                          (context) => AlertDialog(
                                            title: const Text("تأكيد"),
                                            content: const Text(
                                              "هل أنت متأكد من مسح جميع المنتجات؟",
                                            ),
                                            actions: [
                                              TextButton(
                                                child: const Text(
                                                  "إلغاء",
                                                  style: TextStyle(
                                                    color: Color(0xFF11699C),
                                                  ),
                                                ),
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      false,
                                                    ),
                                              ),
                                              TextButton(
                                                child: const Text(
                                                  "مسح",
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      true,
                                                    ),
                                              ),
                                            ],
                                          ),
                                    );

                                    if (confirm == true) {
                                      try {
                                        await ref
                                            .read(cartActionProvider)
                                            .clear();
                                        ref.invalidate(cartProvider);
                                        ref.invalidate(cartCountProvider);
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "تم مسح العربة بالكامل",
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text("خطأ: $e")),
                                        );
                                      }
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(
                                    Icons.shopping_bag,
                                    color: Colors.white,
                                  ),
                                  label: const Text(
                                    "الدفع الآن",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF11699C),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shadowColor: Colors.blueAccent,
                                    elevation: 4,
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => CheckoutScreen(
                                              totalPrice: cart.total,
                                              cartItems: cart.items,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
