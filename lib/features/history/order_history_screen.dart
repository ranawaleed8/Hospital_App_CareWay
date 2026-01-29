import 'package:flutter/material.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List orders = [];
  List filteredOrders = [];
  bool isLoading = true;

  String selectedPaymentMethod = 'الكل';
  String selectedStatus = 'الكل';
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    final _storage = StorageService();
    final token = await _storage.getToken();

    final response = await http.get(
      Uri.parse('http://back.stoneempireegypt.com/api/order'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      setState(() {
        orders = json.decode(response.body);
        isLoading = false;
        applyFilters();
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void applyFilters() {
    setState(() {
      filteredOrders =
          orders.where((order) {
            // تحويل الدفع من عربي إلى إنجليزي للمقارنة
            String paymentMethodAr = selectedPaymentMethod;
            String paymentMethodEn =
                paymentMethodAr == 'كاش'
                    ? 'cash'
                    : paymentMethodAr == 'فيزا'
                    ? 'card'
                    : 'الكل';

            bool matchesPayment =
                paymentMethodEn == 'الكل' ||
                order['payment_method'].toString().toLowerCase().contains(
                  paymentMethodEn,
                );

            bool matchesStatus =
                selectedStatus == 'الكل' ||
                order['status'].toString().toLowerCase() ==
                    selectedStatus.toLowerCase();

            bool matchesDate = true;
            if (selectedDate != null) {
              DateTime orderDate =
                  DateTime.parse(order['created_at']).toLocal();
              matchesDate =
                  orderDate.year == selectedDate!.year &&
                  orderDate.month == selectedDate!.month &&
                  orderDate.day == selectedDate!.day;
            }

            return matchesPayment && matchesStatus && matchesDate;
          }).toList();
    });
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale("ar", "EG"),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        applyFilters(); // لازم جوه setState عشان تعيد بناء الواجهة وتفلتر صح
      });
    }
  }

  Future<Map<String, dynamic>> fetchOrderDetails(int orderId) async {
    final _storage = StorageService();
    final token = await _storage.getToken();

    final response = await http.get(
      Uri.parse('http://back.stoneempireegypt.com/api/order/$orderId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      return {};
    }
  }

  Future<void> deleteOrder(int orderId) async {
    final _storage = StorageService();
    final token = await _storage.getToken();

    final response = await http.delete(
      Uri.parse('http://back.stoneempireegypt.com/api/order/$orderId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("تم حذف الطلب بنجاح")));
      fetchOrders();
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Color(0xFFE07930);
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.cancel_sharp, color: Colors.white),
          ),
          title: Text(
            "عمليات الدفع السابقة",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF11699C),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedPaymentMethod,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            labelText: 'الدفع',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items:
                              ['الكل', 'كاش', 'فيزا']
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value,
                                      child: Text(value),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (val) {
                            selectedPaymentMethod = val!;
                            applyFilters();
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: selectedStatus,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            labelText: 'الحالة',
                            labelStyle: TextStyle(fontSize: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          style: TextStyle(fontSize: 14, color: Colors.black),
                          icon: const Icon(Icons.arrow_drop_down),
                          items:
                              ['الكل', 'pending', 'completed', 'cancelled']
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value,
                                      child: Text(
                                        value == 'pending'
                                            ? 'قيد الانتظار'
                                            : value == 'completed'
                                            ? 'مكتمل'
                                            : value == 'cancelled'
                                            ? 'ملغي'
                                            : 'الكل',
                                        style: TextStyle(fontSize: 14),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (val) {
                            selectedStatus = val!;
                            applyFilters();
                          },
                        ),
                      ),

                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                              locale: const Locale("ar", "EG"),
                            );

                            if (picked != null) {
                              setState(() {
                                selectedDate = picked;
                              });
                              applyFilters();
                            }
                          },
                          icon: const Icon(
                            Icons.date_range,
                            color: Color(0xFF11699C),
                          ),
                          label: Text(
                            selectedDate == null
                                ? "تحديد التاريخ"
                                : DateFormat(
                                  'yyyy-MM-dd',
                                ).format(selectedDate!),
                            style: const TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child:
                      isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : filteredOrders.isEmpty
                          ? const Center(child: Text("لا توجد طلبات."))
                          : ListView.builder(
                            itemCount: filteredOrders.length,
                            itemBuilder: (context, index) {
                              final reversedOrders = List.from(
                                filteredOrders.reversed,
                              );
                              final order = reversedOrders[index];
                              return buildOrderCard(order);
                            },
                          ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOrderCard(order) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.all(10),
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), // 👈 نفس القوس
        side: const BorderSide(
          color: Color(0xFFE07930), // 👈 نفس اللون
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "رقم الطلب: ${order['id']}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF11699C),
              ),
            ),
            Text("الاسم: ${order['name']}"),
            Text("رقم الهاتف: ${order['phone']}"),
            Text("العنوان: ${order['address']}"),
            Text("السعر الكلي: ${order['total_price']} جنيه"),
            Text(
              "طريقة الدفع: ${order['payment_method'] == 'cash' ? 'كاش' : 'فيزا'}",
            ),
            Text(
              "الحالة: ${order['status']}",
              style: TextStyle(
                color: getStatusColor(order['status']),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "التاريخ: ${DateFormat('yyyy-MM-dd – kk:mm').format(DateTime.parse(order['created_at']))}",
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    backgroundColor: Color(0xFFFFFFFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(
                        color: Color(0xFFE07930),
                        width: 1.2,
                      ), // بوردر
                    ),
                  ),
                  onPressed: () async {
                    final details = await fetchOrderDetails(order['id']);
                    showDialog(
                      context: context,
                      builder:
                          (_) => Directionality(
                            textDirection: ui.TextDirection.rtl,
                            child: AlertDialog(
                              title: const Text(
                                "تفاصيل الطلب",
                                style: TextStyle(color: Color(0xFF11699C)),
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("الاسم: ${details['name']}"),
                                  Text("الهاتف: ${details['phone']}"),
                                  Text("العنوان: ${details['address']}"),
                                  Text(
                                    "السعر الكلي: ${details['total_price']} جنيه",
                                  ),
                                  Text("الدفع: ${details['payment_method']}"),
                                  Text("الحالة: ${details['status']}"),
                                  Text(
                                    "عدد المنتجات: ${details['order_items'].length}",
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text(
                                    "إغلاق",
                                    style: TextStyle(color: Color(0xFF11699C)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                    );
                  },
                  icon: const Icon(
                    Icons.info_outline,
                    color: Color(0xFFE07930),
                    size: 20,
                  ),
                  label: const Text(
                    "تفاصيل",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF11699C),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Color(0xFF11699C)),
                  onPressed: () => deleteOrder(order['id']),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
