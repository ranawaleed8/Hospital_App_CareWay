import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

class BookingHistoryScreen extends StatefulWidget {
  final String token;
  const BookingHistoryScreen({super.key, required this.token});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  final String baseUrl = "http://back.stoneempireegypt.com/api";
  List<dynamic> _appointments = [];

  @override
  void initState() {
    super.initState();
    fetchAppointments().then((data) {
      setState(() {
        _appointments = data;
      });
    });
  }

  // جلب كل المواعيد
  Future<List<dynamic>> fetchAppointments() async {
    final response = await http.get(
      Uri.parse("$baseUrl/appointments"),
      headers: {
        "Authorization": "Bearer ${widget.token}",
        "Accept": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<dynamic> appointments = data['appointments'];

      // ✅ نقرأ IDs اللي اتلغت محليًا
      final prefs = await SharedPreferences.getInstance();
      List<String> canceledIds =
          prefs.getStringList('canceled_appointments') ?? [];

      // ✅ نغير حالة أي موعد ID بتاعه موجود ضمن الإلغاءات
      for (var appt in appointments) {
        if (canceledIds.contains(appt['id'].toString())) {
          appt['status'] = 'canceled';
        }
      }

      return appointments;
    } else {
      throw Exception('Failed to load appointments: ${response.statusCode}');
    }
  }

  // جلب تفاصيل موعد
  Future<Map<String, dynamic>> fetchAppointmentDetails(int id) async {
    final response = await http.get(
      Uri.parse("$baseUrl/appointments/$id"),
      headers: {
        "Authorization": "Bearer ${widget.token}",
        "Accept": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['appointment'];
    } else {
      throw Exception(
        'Failed to load appointment details: ${response.statusCode}',
      );
    }
  }

  // إلغاء الحجز
  Future<void> cancelAppointment(int id) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/appointments/$id"),
        headers: {
          "Authorization": "Bearer ${widget.token}",
          "Accept": "application/json",
        },
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        Fluttertoast.showToast(
          msg: "تم إلغاء الحجز بنجاح ✅",
          backgroundColor: Colors.green.shade600,
          textColor: Colors.white,
        );

        if (mounted) {
          setState(() {
            // نحدث الحالة محليًا بدل ما نحذف العنصر
            final index = _appointments.indexWhere(
              (a) => a['id'].toString() == id.toString(),
            );
            if (index != -1) {
              _appointments[index]['status'] = 'canceled';
            }
          });
        }
        final prefs = await SharedPreferences.getInstance();
        List<String> canceledIds =
            prefs.getStringList('canceled_appointments') ?? [];
        if (!canceledIds.contains(id.toString())) {
          canceledIds.add(id.toString());
          await prefs.setStringList('canceled_appointments', canceledIds);
        }
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? "فشل إلغاء الحجز ❌",
          backgroundColor: Colors.red.shade700,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "حدث خطأ: $e",
        backgroundColor: Colors.red.shade700,
        textColor: Colors.white,
      );
    }
  }

  // عرض التفاصيل في BottomSheet
  void showAppointmentDetails(int id) async {
    try {
      final details = await fetchAppointmentDetails(id);
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder:
            (context) => SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 60,
                        height: 6,

                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,

                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    Text(
                      "الدكتور: ${details['doctor_name']}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text("التخصص: ${details['doctor_specialization']}"),
                    const SizedBox(height: 4),
                    Text("اليوم: ${details['day_of_week']}"),
                    const SizedBox(height: 4),
                    Text(
                      "الوقت: ${details['start_time']} - ${details['end_time']}",
                    ),
                    const SizedBox(height: 4),
                    Text("نوع الموعد: ${details['type']}"),
                    const SizedBox(height: 4),
                    Text("الحالة: ${details['status']}"),
                    const SizedBox(height: 4),
                    Text(
                      "الدفع: ${details['payment_status']} (${details['payment_method']})",
                    ),
                    const SizedBox(height: 4),
                    Text("المبلغ: ${details['amount']}"),
                    const SizedBox(height: 4),
                    Text("تم الحجز: ${details['created_at']}"),
                    const SizedBox(height: 4),
                    Text("آخر تحديث: ${details['updated_at']}"),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF11699C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "إغلاق",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "حدث خطأ: $e",
        backgroundColor: Colors.red.shade700,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF11699C),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.cancel_sharp, color: Colors.white),
        ),
        title: const Text(
          'سجل الحجوزات',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body:
          _appointments.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _appointments.length,
                itemBuilder: (context, index) {
                  final appointment = _appointments[index];
                  return Card(
                    elevation: 9,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage:
                                appointment['doctor_image_url'] != null
                                    ? NetworkImage(
                                      appointment['doctor_image_url']!,
                                    )
                                    : null,
                            backgroundColor: Colors.grey.shade300,
                            child:
                                appointment['doctor_image_url'] == null
                                    ? const Icon(
                                      Icons.person,
                                      size: 30,
                                      color: Colors.white,
                                    )
                                    : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appointment['doctor_name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "${appointment['doctor_specialization']}\n${appointment['day_of_week']} ${appointment['start_time']} - ${appointment['end_time']}",
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      appointment['status'] == 'canceled'
                                          ? Colors.grey
                                          : appointment['status'] == 'completed'
                                          ? Colors.green
                                          : Colors.orange,

                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  appointment['status'] == 'canceled'
                                      ? 'تم إلغاء الحجز'
                                      : appointment['status'] == 'completed'
                                      ? 'مكتمل'
                                      : 'قيد الانتظار',

                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 6),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Color(0xFF11699C),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  "التفاصيل",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed:
                                    () => showAppointmentDetails(
                                      appointment['id'],
                                    ),
                              ),
                              const SizedBox(height: 6),
                              appointment['status'] == 'canceled'
                                  ? const SizedBox() // يخفي الزر بعد الإلغاء
                                  : ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text(
                                      "إلغاء",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onPressed: () async {
                                      await cancelAppointment(
                                        appointment['id'],
                                      );
                                    },
                                  ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
