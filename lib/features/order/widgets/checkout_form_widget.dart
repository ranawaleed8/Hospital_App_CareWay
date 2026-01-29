import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geolocator/geolocator.dart';

typedef SubmitOrderCallback = Future<void> Function(
    String paymentMethod,
    Map<String, dynamic> userInfo,
    Position location,
    );

class CheckoutForm extends StatefulWidget {
  final double totalPrice;
  final SubmitOrderCallback onSubmit;

  const CheckoutForm({
    super.key,
    required this.totalPrice,
    required this.onSubmit,
  });

  @override
  State<CheckoutForm> createState() => _CheckoutFormState();
}



class _CheckoutFormState extends State<CheckoutForm> {
  final formKey = GlobalKey<FormState>();
  String? method;
  Position? location;

  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController address = TextEditingController();

  Future<void> _getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("خدمات الموقع غير مفعلة")),
      );
      return;
    }

    // Check permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("تم رفض إذن الموقع")),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("اذونات الموقع مرفوضة بشكل دائم")),
      );
      return;
    }

    // Get current position
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() => location = pos);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("تم تحديد الموقع")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text("طريقة الدفع"),
          Row(
            children: [
              ChoiceChip(
                label: const Text("كاش"),
                selected: method == "cash",
                onSelected: (_) => setState(() => method = "cash"),
              ),
              const SizedBox(width: 10),
              ChoiceChip(
                label: const Text("فيزا"),
                selected: method == "visa",
                onSelected: (_) => setState(() => method = "visa"),
              ),
            ],
          ),
          TextFormField(controller: name, decoration: const InputDecoration(labelText: "الاسم")),
          TextFormField(controller: phone, decoration: const InputDecoration(labelText: "الهاتف")),
          TextFormField(controller: address, decoration: const InputDecoration(labelText: "العنوان")),

          const SizedBox(height: 10),

          // زرار تحديد الموقع
          ElevatedButton.icon(
            onPressed: _getLocation,
            icon: const Icon(Icons.location_on),
            label: Text(location == null ? "تحديد الموقع" : "تم تحديد الموقع"),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              if (method == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("اختر طريقة الدفع")),
                );
                return;
              }
              if (location == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("حدد الموقع")),
                );
                return;
              }

              final userInfo = {
                "name": name.text,
                "phone": phone.text,
                "address": address.text,
              };

              widget.onSubmit(method!, userInfo, location!);
            },
            child: const Text("تأكيد الطلب"),
          ),
        ],
      ),
    );
  }
}
