import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/cart/providers/cart_provider.dart';
import 'package:g_project/features/home/layout.dart';
import 'package:g_project/features/home/screens/pharmacy_screen.dart';

class OrderConfirmationScreen extends ConsumerWidget {
  final String orderId;
  final double totalPrice;
  final String method; // "cash" أو "visa"

  const OrderConfirmationScreen({
    super.key,
    required this.orderId,
    required this.totalPrice,
    required this.method,
  });

  @override
  Widget build(BuildContext context , WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 100),
              const SizedBox(height: 20),
              Text(
                "! تم إرسال طلبك بنجاح",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // رقم الطلب
              _infoRow("رقم الطلب:", orderId),

              // إجمالي السعر
              _infoRow(
                "إجمالي السعر:",
                "${totalPrice.toStringAsFixed(2)} جنيه",
              ),

              // وسيلة الدفع
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async{
                  // تفريغ السلة
                  ref.invalidate(cartCountProvider);
                  // العودة للرئيسية
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => HomeLayout()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF11699C),
                  padding: EdgeInsets.symmetric(horizontal: 60, vertical: 12),
                ),
                child: Text(
                  "تم",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 18),
          children: [
            TextSpan(
              text: "$label ",
              style: TextStyle(
                color: Color(0xFF11699C),
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(text: value, style: TextStyle(color: Colors.black)),
          ],
        ),
      ),
    );
  }
}
