import 'package:flutter/material.dart';
import 'package:flutter_paymob_egypt/flutter_paymob_egypt.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/order/models/order_request.dart';
import 'package:g_project/features/order/providers/order_provider.dart';
import 'package:g_project/features/order/screens/order_confirmation_screen.dart';
import 'package:g_project/shared/services/toast_manager.dart';

class PaymobScreen extends ConsumerWidget {
  PaymobScreen({super.key, required this.totalPrice, required this.request});
  final double totalPrice;
  OrderRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FlutterPaymobPayment(
      cardInfo: CardInfo(
        apiKey:
            "ZXlKaGJHY2lPaUpJVXpVeE1pSXNJblI1Y0NJNklrcFhWQ0o5LmV5SmpiR0Z6Y3lJNklrMWxjbU5vWVc1MElpd2ljSEp2Wm1sc1pWOXdheUk2TVRBeU9EY3pNaXdpYm1GdFpTSTZJbWx1YVhScFlXd2lmUS43VkRSZGdJVkV4by1uTGI4UXpQbVl3SWpNdXJ6YllqYWhYaldDX2VLTTc0RjJfU1N1RGNPYnN4ZEtnT01LckNHUWhmSUJKZTBNTFhyd2FvTVp2TVBWZw==",
        iframesID: "905590",
        integrationID: "5004668",
      ),
      totalPrice: totalPrice,
      successResult: (data) async {
        debugPrint("✅ Payment success: ${data["order_id"]}");

        request = request.copyWith(
          paymobOrderId: data["order_id"].toString(),
          paymentStatus: "completed",
        );

        final result = await ref
            .read(orderProvider.notifier)
            .submitOrder(request);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) => OrderConfirmationScreen(
                  orderId: data['order_id'].toString(),
                  totalPrice: totalPrice,
                  method: "visa",
                ),
          ),
        );
      },
      errorResult: (error) {
        ToastManager.showError(error.toString());
      },
    );
  }
}
