import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:g_project/shared/services/toast_manager.dart';
import 'package:http/http.dart' as http;
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:url_launcher/url_launcher.dart';

enum MedicalFilter { all, diseases, medications, visits }

class MedicalDataPage extends StatefulWidget {
  const MedicalDataPage({Key? key}) : super(key: key);

  @override
  State<MedicalDataPage> createState() => _MedicalDataPageState();
}

class _MedicalDataPageState extends State<MedicalDataPage> {
  Map<String, dynamic>? medicalData;
  bool isLoading = true;
  String? errorMessage;

  final String baseUrl = "http://back.stoneempireegypt.com/api/patient";

  MedicalFilter selectedFilter = MedicalFilter.all;
  List<Map<String, dynamic>> visits = [];
  bool isLoadingVisits = false; // لو حابة تحميل منفصل
  @override
  void initState() {
    super.initState();
    fetchMedicalData();
  }

  void _showModernConfirmDialog({
    required BuildContext context,
    required String title,
    required String message,
    required String confirmText,
    required VoidCallback onConfirm,
    Color confirmColor = Colors.red,
  }) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: confirmColor),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    color: confirmColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "إلغاء",
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onConfirm,
                icon: const Icon(Icons.check, size: 18, color: Colors.white),
                label: Text(confirmText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: confirmColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  elevation: 4,
                ),
              ),
            ],
          ),
    );
  }

  Future<void> fetchMedicalData({bool refreshVisitsOnly = false}) async {
    if (!refreshVisitsOnly) {
      setState(() => isLoading = true);
    }

    final storage = StorageService();
    final token = await storage.getToken();
    if (token == null) {
      setState(() {
        isLoading = false;
        errorMessage = "لم يتم العثور على التوكن";
      });
      return;
    }

    try {
      // جلب البيانات الطبية العامة
      final medicalResponse = await http.get(
        Uri.parse("$baseUrl/medical-data"),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      // جلب الزيارات
      final visitsResponse = await http.get(
        Uri.parse("$baseUrl/visits"),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (medicalResponse.statusCode == 200 &&
          visitsResponse.statusCode == 200) {
        final medicalJson = jsonDecode(medicalResponse.body);
        final visitsJson = jsonDecode(visitsResponse.body);

        if (medicalJson['success'] && visitsJson['success']) {
          setState(() {
            medicalData = medicalJson['data'];
            visits = List<Map<String, dynamic>>.from(visitsJson['visits']);
            isLoading = false;
            errorMessage = null;
          });
        } else {
          throw Exception("فشل في جلب البيانات");
        }
      } else {
        throw Exception("فشل الاتصال بالسيرفر");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> _openPdfReport(String pdfUrl) async {
    final Uri url = Uri.parse(pdfUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ToastManager.showError("لا يمكن فتح التقرير");
    }
  }

  // باقي الدوال زي ما هي (resolveDisease, stopMedication, getStatusColor, إزالة التكرارات)
  Future<void> resolveDisease(int diseaseId) async {
    final storage = StorageService();
    final token = await storage.getToken();
    if (token == null) return;

    final response = await http.put(
      Uri.parse("$baseUrl/diseases/$diseaseId/resolve"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      ToastManager.showSuccess("تم إنهاء المرض بنجاح");
      fetchMedicalData();
    }
  }

  Future<void> stopMedication(int medId) async {
    final storage = StorageService();
    final token = await storage.getToken();
    if (token == null) return;

    final response = await http.put(
      Uri.parse("$baseUrl/medications/$medId/stop"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      ToastManager.showSuccess("تم إيقاف الدواء بنجاح");

      fetchMedicalData();
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'active':
      case 'chronic':
        return Colors.red.shade700;
      case 'resolved':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> _removeDuplicateDiseases(List<dynamic> rawList) {
    final Set<String> seen = {};
    final List<Map<String, dynamic>> unique = [];

    for (var item in rawList) {
      final disease = item as Map<String, dynamic>;
      final key =
          "${disease['disease_name']}_${disease['status']}_${disease['source']}";
      if (!seen.contains(key)) {
        seen.add(key);
        unique.add(disease);
      }
    }
    return unique;
  }

  List<Map<String, dynamic>> _removeDuplicateMedications(
    List<dynamic> rawList,
  ) {
    final Set<String> seen = {};
    final List<Map<String, dynamic>> unique = [];

    for (var item in rawList) {
      final med = item as Map<String, dynamic>;
      final String name = med['medication_name']?.toString() ?? '';
      final String dose = med['dose']?.toString() ?? '';
      final String frequency = med['frequency']?.toString() ?? '';
      final bool isActive = (med['is_active'] == 1 || med['is_active'] == true);
      final String source = med['source']?.toString() ?? '';
      final String key = "$name|$dose|$frequency|$isActive|$source";

      if (!seen.contains(key)) {
        seen.add(key);
        unique.add(med);
      }
    }
    return unique;
  }

  String _formatDate(dynamic dateString) {
    if (dateString == null) return "غير محدد";
    try {
      final DateTime date = DateTime.parse(dateString.toString());
      return "${date.day}/${date.month}/${date.year}";
      // لو عايزة مع الساعة كمان:
      // return "${date.day}/${date.month}/${date.year} - ${date.hour}:${date.minute}";
    } catch (e) {
      return "غير معروف";
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> diseases =
        medicalData?['diseases'] != null
            ? _removeDuplicateDiseases(
              (medicalData!['diseases'] as List).cast<Map<String, dynamic>>(),
            )
            : <Map<String, dynamic>>[];

    final List<Map<String, dynamic>> medications =
        medicalData?['medications'] != null
            ? _removeDuplicateMedications(
              (medicalData!['medications'] as List)
                  .cast<Map<String, dynamic>>(),
            )
            : <Map<String, dynamic>>[];

    // تحديد ما سيظهر حسب الفلتر
    bool showDiseases =
        selectedFilter == MedicalFilter.all ||
        selectedFilter == MedicalFilter.diseases;
    bool showMedications =
        selectedFilter == MedicalFilter.all ||
        selectedFilter == MedicalFilter.medications;
    bool showVisits =
        selectedFilter == MedicalFilter.all ||
        selectedFilter == MedicalFilter.visits;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_circle_right,
            color: Colors.black,
            size: 30,
          ),
        ),
        title: const Text(
          "بياناتي الطبية",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF000000),
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
      ),
      body:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xB211699C)),
              )
              : errorMessage != null
              ? Center(
                child: Text(
                  "خطأ: $errorMessage",
                  style: const TextStyle(color: Colors.red),
                ),
              )
              : RefreshIndicator(
                onRefresh: fetchMedicalData,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // === الفلتر العلوي الأنيق ===
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip("الكل", MedicalFilter.all),
                              const SizedBox(width: 10),
                              _buildFilterChip(
                                "الأمراض",
                                MedicalFilter.diseases,
                              ),
                              const SizedBox(width: 10),
                              _buildFilterChip(
                                "الأدوية",
                                MedicalFilter.medications,
                              ),
                              const SizedBox(width: 10),
                              _buildFilterChip(
                                "الزيارات",
                                MedicalFilter.visits,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          // إذا كان الفلتر "الزيارات" → نعرض رسالة "قريبًا"
                          // الزيارات
                          List<Widget> sections = [];
                          if (selectedFilter == MedicalFilter.visits ||
                              selectedFilter == MedicalFilter.all) {
                            sections.add(
                              const Text(
                                "سجل الزيارات الطبية",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF000000),
                                ),
                              ),
                            );
                            sections.add(const SizedBox(height: 12));

                            if (visits.isEmpty) {
                              sections.add(
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 30),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.event_busy,
                                        size: 70,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 16),
                                      Text(
                                        "لا توجد زيارات مسجلة حالياً",
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              sections.addAll(
                                visits.map((visit) {
                                  final int visitId = visit['id'];
                                  final String? visitDate = visit['visit_date'];
                                  final Map<String, dynamic> doctor =
                                      visit['doctor'];
                                  final String doctorName =
                                      doctor['name'] ?? "دكتور غير معروف";

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Card(
                                      elevation: 9,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      color: Colors.white,
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.local_hospital_rounded,
                                              color: Color(0xFF11699C),
                                              size: 34,
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    doctorName,
                                                    style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    visitDate != null
                                                        ? "تاريخ الزيارة: ${_formatDate(visitDate)}"
                                                        : "تاريخ الزيارة: غير محدد",
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    "رقم الزيارة: #$visitId",
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.blueGrey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // زر عرض التقرير
                                            GestureDetector(
                                              onTap: () async {
                                                final reportUrl =
                                                    "$baseUrl/visits/$visitId/report";
                                                final storage =
                                                    StorageService();
                                                final token =
                                                    await storage.getToken();
                                                if (token == null) {
                                                  ToastManager.showError(
                                                    "غير مسموح",
                                                  );
                                                  return;
                                                }

                                                try {
                                                  final response = await http
                                                      .get(
                                                        Uri.parse(reportUrl),
                                                        headers: {
                                                          'Authorization':
                                                              'Bearer $token',
                                                        },
                                                      );

                                                  if (response.statusCode ==
                                                      200) {
                                                    final json = jsonDecode(
                                                      response.body,
                                                    );
                                                    if (json['success']) {
                                                      final String pdfUrl =
                                                          json['pdf_url'] ??
                                                          json['download_url'];
                                                      _openPdfReport(pdfUrl);
                                                    } else {
                                                      ToastManager.showError(
                                                        "التقرير غير جاهز بعد",
                                                      );
                                                    }
                                                  } else {
                                                    ToastManager.showError(
                                                      "فشل في جلب التقرير",
                                                    );
                                                  }
                                                } catch (e) {
                                                  ToastManager.showError(
                                                    "خطأ في الاتصال",
                                                  );
                                                }
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                      vertical: 10,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFF11699C,
                                                  ).withOpacity(0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(30),
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFF11699C,
                                                    ).withOpacity(0.5),
                                                    width: 1.8,
                                                  ),
                                                ),
                                                child: const Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.picture_as_pdf,
                                                      color: Color(0xFF11699C),
                                                      size: 20,
                                                    ),
                                                    SizedBox(width: 6),
                                                    Text(
                                                      "التقرير",
                                                      style: TextStyle(
                                                        color: Color(
                                                          0xFF11699C,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            }

                            if (selectedFilter == MedicalFilter.visits) {
                              sections.add(const SizedBox(height: 40));
                            } else {
                              sections.add(const SizedBox(height: 24));
                            }
                          }

                          // الأمراض
                          if (showDiseases) {
                            sections.add(
                              const Text(
                                "الأمراض المسجلة",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF000000),
                                ),
                              ),
                            );
                            sections.add(const SizedBox(height: 12));

                            if (diseases.isEmpty) {
                              sections.add(
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Text(
                                    "لا توجد أمراض مسجلة حالياً",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              );
                            } else {
                              sections.addAll(
                                diseases.map((disease) {
                                  final bool isResolved =
                                      disease['status'] == 'resolved';
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Card(
                                      // نفس الكارد بتاعك بالظبط
                                      elevation: 9,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      color: Colors.white,
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.sick,
                                              color: getStatusColor(
                                                disease['status'],
                                              ),
                                              size: 32,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    disease['disease_name'],
                                                    style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      const Text(
                                                        "الحالة: ",
                                                        style: TextStyle(
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      Text(
                                                        disease['status'] ==
                                                                'chronic'
                                                            ? "مزمن"
                                                            : disease['status'] ==
                                                                'active'
                                                            ? "نشط"
                                                            : "منتهي",
                                                        style: TextStyle(
                                                          color: getStatusColor(
                                                            disease['status'],
                                                          ),
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Text(
                                                    "المصدر: ${disease['source'] == 'doctor' ? 'الطبيب' : 'أنا'}",
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    "مسجل في: ${_formatDate(disease['created_at'])}",
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                  if (disease['updated_at'] !=
                                                      disease['created_at'])
                                                    Text(
                                                      "تم التحديث: ${_formatDate(disease['updated_at'])}",
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.blueGrey,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            if (!isResolved &&
                                                disease['source'] == 'patient')
                                              // بديل أنيق جدًا للزر القديم
                                              GestureDetector(
                                                onTap:
                                                    () => _showModernConfirmDialog(
                                                      context: context,
                                                      title: "إنهاء المرض",
                                                      message:
                                                          "هل تريد وضع علامة «منتهي» على\n${disease['disease_name']}؟",
                                                      confirmText: "نعم، إنهاء",
                                                      onConfirm: () {
                                                        Navigator.pop(context);
                                                        resolveDisease(
                                                          disease['id'],
                                                        );
                                                      },
                                                    ),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 8,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green
                                                        .withOpacity(0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                    border: Border.all(
                                                      color: Colors.green
                                                          .withOpacity(0.4),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const Icon(
                                                        Icons
                                                            .check_circle_rounded,
                                                        color: Colors.teal,
                                                        size: 18,
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        "إنهاء",
                                                        style: TextStyle(
                                                          color:
                                                              Colors
                                                                  .teal
                                                                  .shade700,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            }
                            sections.add(const SizedBox(height: 24));
                          }

                          // الأدوية
                          if (showMedications) {
                            sections.add(
                              const Text(
                                "الأدوية الحالية والسابقة",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF000000),
                                ),
                              ),
                            );
                            sections.add(const SizedBox(height: 12));

                            if (medications.isEmpty) {
                              sections.add(
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Text(
                                    "لا توجد أدوية مسجلة حالياً",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              );
                            } else {
                              sections.addAll(
                                medications.map((med) {
                                  final bool isActive =
                                      med['is_active'] == 1 ||
                                      med['is_active'] == true;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Card(
                                      elevation: 9,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      color: Colors.white,
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.medication,
                                              color:
                                                  isActive
                                                      ? Color(0xFF11699C)
                                                      : Colors.grey,
                                              size: 32,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    med['medication_name'],
                                                    style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    "${med['dose']} • ${med['frequency']}",
                                                  ),
                                                  if (med['duration'] != null)
                                                    Text(
                                                      "المدة: ${med['duration']}",
                                                    ),
                                                  if (med['doctor_notes'] !=
                                                      null)
                                                    Text(
                                                      "ملاحظات الطبيب: ${med['doctor_notes']}",
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  Text(
                                                    "المصدر: ${med['source'] == 'doctor' ? 'الطبيب' : 'أنا'}",
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    "بدأ في: ${med['start_date'] != null ? _formatDate(med['start_date']) : 'غير محدد'}",
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                  if (med['end_date'] != null)
                                                    Text(
                                                      "انتهى في: ${_formatDate(med['end_date'])}",
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.redAccent,
                                                      ),
                                                    )
                                                  else if (!isActive)
                                                    Text(
                                                      "متوقف منذ: ${_formatDate(med['updated_at'])}",
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.redAccent,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                            if (isActive &&
                                                med['source'] == 'patient')
                                              GestureDetector(
                                                onTap:
                                                    () => _showModernConfirmDialog(
                                                      context: context,
                                                      title: "إيقاف الدواء",
                                                      message:
                                                          "هل تريد إيقاف تناول\n${med['medication_name']}؟",
                                                      confirmText: "نعم، إيقاف",
                                                      confirmColor: Colors.red,
                                                      onConfirm: () {
                                                        Navigator.pop(context);
                                                        stopMedication(
                                                          med['id'],
                                                        );
                                                      },
                                                    ),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 8,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.red
                                                        .withOpacity(0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                    border: Border.all(
                                                      color: Colors.red
                                                          .withOpacity(0.4),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const Icon(
                                                        Icons
                                                            .stop_circle_rounded,
                                                        color: Colors.red,
                                                        size: 18,
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        "إيقاف",
                                                        style: TextStyle(
                                                          color:
                                                              Colors
                                                                  .red
                                                                  .shade700,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            if (!isActive)
                                              const Chip(
                                                label: Text(
                                                  "متوقف",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                backgroundColor: Colors.grey,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            }
                          }

                          return sections.isNotEmpty
                              ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: sections,
                              )
                              : const Center(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 100),
                                  child: Text(
                                    "لا توجد بيانات لعرضها",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              );
                        }, childCount: 1),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  // زر الفلتر الأنيق
  Widget _buildFilterChip(String label, MedicalFilter filter) {
    bool isSelected = selectedFilter == filter;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = filter;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 18.5, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF11699C) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFF000000), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF000000),
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
