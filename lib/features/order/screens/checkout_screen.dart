import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_paymob_egypt/flutter_paymob_egypt.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:g_project/features/cart/models/cart_item.dart';
import 'package:g_project/features/order/models/order_item.dart';
import 'package:g_project/features/order/models/order_request.dart';
import 'package:g_project/features/order/providers/order_provider.dart';
import 'package:g_project/features/order/screens/paymob_screen.dart';
import 'package:g_project/features/order/screens/order_confirmation_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final List<CartItem> cartItems;
  final double totalPrice;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.totalPrice,
  });

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

enum PaymentMethod { cash, visa }

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  PaymentMethod? _method;
  final formKey = GlobalKey<FormState>();
  Position? location;
  bool loadingLocation = false;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _buildingController = TextEditingController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _apartmentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final _storage = StorageService();

    final user = jsonDecode(await _storage.getUser() ?? '{}');
    if (user != null) {
      setState(() {
        _nameController.text = user["name"] ?? "";
        _firstNameController.text = user["name"]?.split(" ").first ?? "";
        _lastNameController.text =
            user["name"]?.split(" ").skip(1).join(" ") ?? "";
        _emailController.text = user["email"] ?? "";
        _phoneController.text = user["phone"] ?? "";
        _addressController.text = user["address"] ?? "";
      });
    }
  }

  Future<void> _sendLocationToField() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      setState(() {
        location = position;
      });

      await _fillAddressFromLocation();
    } catch (e) {
      debugPrint("❌ خطأ في تحديد الموقع: $e");
    }
  }

  Future<void> _fillAddressFromLocation() async {
    if (location == null) return;
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location!.latitude,
        location!.longitude,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        setState(() {
          _cityController.text = placemark.administrativeArea ?? '';
          _streetController.text = placemark.street ?? '';
          _countryController.text = placemark.country ?? '';
        });
      }
    } catch (e) {
      debugPrint("❌ فشل في جلب العنوان: $e");
    }
  }

  Future<void> _submitOrder() async {
    if (!formKey.currentState!.validate()) return;
    if (location == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("يجب تحديد الموقع")));
      return;
    }

    // تحويل CartItem -> OrderItem
    final orderItems =
        widget.cartItems
            .map(
              (item) => OrderItem(
                productId: item.id,
                quantity: item.quantity,
                price: item.price,
              ),
            )
            .toList();

    // بناء الطلب
    final request = OrderRequest(
      paymentMethod: _method == PaymentMethod.cash ? "cash" : "visa",
      totalPrice: widget.totalPrice,
      latitude: location!.latitude,
      longitude: location!.longitude,
      userInfo: {
        if (_method == PaymentMethod.cash) ...{
          "name": _nameController.text,
          "phone": _phoneController.text,
          "address": _addressController.text,
        } else ...{
          "first_name": _firstNameController.text,
          "last_name": _lastNameController.text,
          "email": _emailController.text,
          "phone": _phoneController.text,
          "country": _countryController.text,
          "city": _cityController.text,
          "street": _streetController.text,
          "building": _buildingController.text,
          "floor": _floorController.text,
          "apartment": _apartmentController.text,
        },
      },
      items: orderItems,
    );

    if (_method == PaymentMethod.cash) {
      // 🔹 مباشرة استدعاء الـ API للكاش
      await ref.read(orderProvider.notifier).submitOrder(request);
    } else {
      // 🔹 لو فيزا → ندخل PaymobScreen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) =>
                  PaymobScreen(totalPrice: widget.totalPrice, request: request),
        ),
      );
    }
  }

  Widget _buildMethodButton(String label, IconData icon, PaymentMethod method) {
    final isSelected = _method == method;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
        child: ElevatedButton.icon(
          icon: Icon(
            icon,
            size: 25,
            color: isSelected ? Colors.white : Color(0xFF11699C),
          ),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor:
                isSelected ? const Color(0xFF11699C) : Colors.white,
            foregroundColor: isSelected ? Colors.white : Color(0xFFE07930),
            side: const BorderSide(color: Color(0xFF11699C)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          onPressed: () => setState(() => _method = method),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        textAlign: TextAlign.right,
        validator:
            isRequired
                ? (val) => val == null || val.isEmpty ? "هذا الحقل مطلوب" : null
                : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    ref.listen(orderProvider, (prev, next) {
      next.whenOrNull(
        data: (res) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (_) => OrderConfirmationScreen(
                    orderId: res['order_id'].toString(),
                    totalPrice: widget.totalPrice,
                    method: _method == PaymentMethod.cash ? "cash" : "visa",
                  ),
            ),
          );
        },
        error: (err, _) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("فشل: $err")));
        },
      );
    });

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF11699C),
            ),
          ),
          title: const Text(
            "إتمام الطلب",
            style: TextStyle(
              color: Color(0xFF11699C),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          centerTitle: true,
        ),
        body: Container(
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE6F0F6), Colors.white, Color(0xFFE6F0F6)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "اختر طريقة الدفع",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF11699C),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            _buildMethodButton(
                              "كاش",
                              Icons.attach_money_rounded,
                              PaymentMethod.cash,
                            ),
                            const SizedBox(width: 10),
                            _buildMethodButton(
                              "فيزا",
                              Icons.credit_card_rounded,
                              PaymentMethod.visa,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_method != null)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _buildForm(orderState),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(AsyncValue<Map<String, dynamic>> orderState) {
    return Form(
      key: formKey,
      child: Container(
        key: ValueKey(_method),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_method == PaymentMethod.cash) ...[
              _buildTextField("الاسم", Icons.person, _nameController),
              _buildTextField("رقم الهاتف", Icons.phone, _phoneController),
              _buildTextField(
                "العنوان",
                Icons.home,
                _addressController,
                isRequired: false,
              ),
            ] else ...[
              _buildTextField(
                "الاسم الأول",
                Icons.person,
                _firstNameController,
              ),
              _buildTextField(
                "الاسم الأخير",
                Icons.person,
                _lastNameController,
              ),
              _buildTextField(
                "البريد الإلكتروني",
                Icons.email,
                _emailController,
              ),
              _buildTextField("رقم الهاتف", Icons.phone, _phoneController),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton(
                  onPressed: () async {
                    setState(() => loadingLocation = true);
                    await _sendLocationToField();
                    setState(() => loadingLocation = false);
                  },
                  icon: const Icon(
                    Icons.my_location_rounded,
                    size: 30,
                    color: Color(0xFF11699C),
                  ),
                  tooltip: "تحديد موقعي",
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F9F9),
                      border: Border.all(color: const Color(0xFF11699C)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      location != null
                          ? 'موقعي: ${location!.latitude.toStringAsFixed(5)}, ${location!.longitude.toStringAsFixed(5)}'
                          : 'لم يتم تحديد الموقع بعد',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                if (location != null)
                  IconButton(
                    icon: const Icon(
                      Icons.map_rounded,
                      color: Color(0xFFE07930),
                    ),
                    tooltip: "عرض على الخريطة",
                    onPressed: () {
                      final url =
                          'https://www.google.com/maps/search/?api=1&query=${location!.latitude},${location!.longitude}';
                      launchUrl(Uri.parse(url));
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (_method == PaymentMethod.visa) ...[
              _buildTextField("الدولة", Icons.flag, _countryController),
              _buildTextField("المحافظة", Icons.location_city, _cityController),
              _buildTextField("العنوان", Icons.streetview, _streetController),
              _buildTextField("المبنى", Icons.business, _buildingController),
              _buildTextField("الطابق", Icons.stairs, _floorController),
              _buildTextField(
                "الشقة",
                Icons.door_front_door,
                _apartmentController,
              ),
            ],
            const SizedBox(height: 5),
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 180,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF11699C), Color(0xFF11699C)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: orderState is AsyncLoading ? null : _submitOrder,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child:
                      orderState is AsyncLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                            "تأكيد الطلب",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
            ),
            const SizedBox(height: 5),
          ],
        ),
      ),
    );
  }
}
