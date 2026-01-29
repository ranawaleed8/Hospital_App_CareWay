import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:g_project/shared/services/toast_manager.dart';
import 'package:http/http.dart' as http;
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:url_launcher/url_launcher.dart';

class MedicalSurveyScreen extends StatefulWidget {
  const MedicalSurveyScreen({Key? key}) : super(key: key);

  @override
  State<MedicalSurveyScreen> createState() => _MedicalSurveyScreenState();
}

class _MedicalSurveyScreenState extends State<MedicalSurveyScreen> {
  bool isLoading = true;
  bool isSubmitting = false;

  // العادات
  late TextEditingController smokingController;
  late TextEditingController caffeineController;
  late TextEditingController exerciseController;
  late TextEditingController sleepController;
  late TextEditingController notesController;

  List<Map<String, String>> diseases = [];
  List<Map<String, String>> medications = [];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    smokingController = TextEditingController();
    caffeineController = TextEditingController();
    exerciseController = TextEditingController();
    sleepController = TextEditingController(text: '8');
    notesController = TextEditingController();
    fetchSurveyData();
  }

  // جلب البيانات من السيرفر
  Future<void> fetchSurveyData() async {
    final storage = StorageService();
    final token = await storage.getToken();
    if (token == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('http://back.stoneempireegypt.com/api/patient/survey'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true) {
          final data = json['data'];

          setState(() {
            final habits = data['habits'] ?? {};
            smokingController.text = habits['smoking'] ?? 'No';
            caffeineController.text = habits['caffeine'] ?? '';
            exerciseController.text = habits['exercise'] ?? '';
            sleepController.text = habits['sleep_hours']?.toString() ?? '8';
            notesController.text = habits['notes'] ?? '';

            // الأمراض
            final diseaseList =
                (data['diseases'] as List? ?? [])
                    .where(
                      (d) =>
                          d['status'] == 'chronic' || d['status'] == 'active',
                    )
                    .toList();

            final diseaseMap = <String, Map<String, String>>{};
            for (var d in diseaseList) {
              final name = d['disease_name']?.toString().trim() ?? '';
              if (name.isNotEmpty) {
                diseaseMap[name] = {
                  'disease_name': name,
                  'status': d['status'].toString(),
                };
              }
            }
            diseases = diseaseMap.values.toList();

            // الأدوية
            final medList =
                (data['medications'] as List? ?? [])
                    .where(
                      (m) =>
                          m['is_active'] == 1 ||
                          m['is_active'] == true ||
                          m['is_active'] == '1',
                    )
                    .toList();

            final medMap = <String, Map<String, String>>{};
            for (var m in medList) {
              final name = m['medication_name']?.toString().trim() ?? '';
              final dose = (m['dose'] ?? '').toString().trim();
              final freq = (m['frequency'] ?? '').toString().trim();
              final key = '$name|$dose|$freq';
              if (name.isNotEmpty) {
                medMap[key] = {
                  'medication_name': name,
                  'dose': dose,
                  'frequency': freq,
                  'duration': (m['duration'] ?? '').toString().trim(),
                  'patient_notes': (m['patient_notes'] ?? '').toString().trim(),
                };
              }
            }
            medications = medMap.values.toList();
          });
        }
      }
    } catch (e) {
      print("Error fetching survey: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // إرسال البيانات
  Future<void> submitSurvey() async {
    final storage = StorageService();
    final token = await storage.getToken();
    if (token == null) return;

    setState(() => isSubmitting = true);

    final body = {
      "habits": {
        "smoking":
            smokingController.text.trim().isEmpty
                ? "No"
                : smokingController.text.trim(),
        "caffeine": caffeineController.text.trim(),
        "exercise": exerciseController.text.trim(),
        "sleep_hours": int.tryParse(sleepController.text) ?? 8,
        "notes": notesController.text.trim(),
      },
      "diseases": diseases,
      "medications":
          medications.map((m) {
            return {
              "medication_name": m['medication_name'],
              "dose": m['dose'],
              "frequency": m['frequency'],
              "duration": m['duration'],
              "patient_notes": m['patient_notes'],
            };
          }).toList(),
    };

    try {
      final response = await http.post(
        Uri.parse('http://back.stoneempireegypt.com/api/patient/survey'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      print(
        "Survey Response: ${response.statusCode} ${response.body}",
      ); // أضف السطر ده للديباج

      final json = jsonDecode(response.body);

      // السطر المهم: نقبل 200 و 201 وأي 2xx
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          json['success'] == true) {
        ToastManager.showSuccess("تم حفظ الاستبيان بنجاح");
        if (mounted) Navigator.pop(context, true); // راجع بـ true
      } else {
        throw Exception(json['message'] ?? 'فشل في حفظ الاستبيان');
      }
    } catch (e) {
      print("Survey Error: $e"); // للديباج
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("خطأ: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F9FF),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF11699C)),
        ),
      );
    }

    int filledFields = 0;
    if (smokingController.text.isNotEmpty) filledFields++;
    if (caffeineController.text.isNotEmpty) filledFields++;
    if (exerciseController.text.isNotEmpty) filledFields++;
    if (sleepController.text.isNotEmpty) filledFields++;
    if (diseases.isNotEmpty) filledFields += 2;
    if (medications.isNotEmpty) filledFields += 2;
    double progress = (filledFields / 10).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "الاستبيان الطبي",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.health_and_safety,
                          size: 80,
                          color: Colors.teal.withOpacity(0.9),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "ساعدنا نعتني بصحتك بشكل أفضل",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "البيانات دي سرية 100% وهتساعد الدكتور يقدملك أفضل علاج",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Progress
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "تم الإكمال",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            "${(progress * 100).toInt()}%",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.teal,
                        ),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // ========== بدل كل الـ _buildModernSection بتاع العادات ==========
                  Container(
                    margin: const EdgeInsets.only(bottom: 30),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0x9411699C),

                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.accessibility_new,
                              color: Colors.white,
                              size: 32,
                            ),
                            SizedBox(width: 12),
                            Text(
                              "عاداتك اليومية",
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // كل سؤال في كارت أبيض منفصل
                        _buildCleanQuestionCard(
                          question: "هل تدخن؟",
                          example:
                              "مثال: لا أدخن أبدًا • أدخن ١٠ سجائر يوميًا • كنت أدخن وتوقفت",
                          controller: smokingController,
                        ),
                        const SizedBox(height: 18),
                        _buildCleanQuestionCard(
                          question:
                              "عدد أكواب الكافيين (قهوة/شاي/مشروبات طاقة) في اليوم؟",
                          example: "مثال: ٢ كوب • ٥ أكواب • لا أشرب كافيين",
                          controller: caffeineController,
                        ),
                        const SizedBox(height: 18),
                        _buildCleanQuestionCard(
                          question: "كام مرة تمارس الرياضة في الأسبوع؟",
                          example:
                              "مثال: لا أمارس • ٣ مرات أسبوعيًا • يوميًا مشي ساعة",
                          controller: exerciseController,
                        ),
                        const SizedBox(height: 18),
                        _buildCleanQuestionCard(
                          question: "كام ساعة بتنام فعليًا كل يوم؟",
                          example: "مثال: ٦ ساعات • ٨ ساعات • أقل من ٥ ساعات",
                          controller: sleepController,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 18),
                        _buildCleanQuestionCard(
                          question: "ملاحظات إضافية (اختياري)",
                          example:
                              "لو فيه أي حاجة مهمة زي التوتر • نقص التركيز • ألم مزمن • اكتبها هنا",
                          controller: notesController,
                          maxLines: 4,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // الأمراض
                  _buildModernEditableSection(
                    title: "الأمراض الحالية أو المزمنة",
                    icon: Icons.sick_rounded,
                    color: Colors.white,
                    items: diseases,
                    itemBuilder:
                        (item) =>
                            "${item['disease_name']} • ${item['status'] == 'chronic' ? 'مزمن' : 'حالي'}",
                    onAdd: _showAddDiseaseDialog,
                    onRemove: (i) => setState(() => diseases.removeAt(i)),
                    emptyText: "ما عندكش أمراض حالية؟ تمام جدًا!",
                  ),

                  const SizedBox(height: 25),

                  // الأدوية
                  _buildModernEditableSection(
                    title: "الأدوية اللي بتاخدها حاليًا",
                    icon: Icons.medication_rounded,
                    color: Colors.white,
                    items: medications,
                    itemBuilder:
                        (item) =>
                            "${item['medication_name']} • ${item['dose']} • ${item['frequency']}",
                    onAdd: _showAddMedicationDialog,
                    onRemove: (i) => setState(() => medications.removeAt(i)),
                    emptyText: "لو ما بتاخدش أدوية حاليًا، خليها فاضية",
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),

            // زر الإرسال العائم
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: isSubmitting ? null : submitSurvey,
                  icon:
                      isSubmitting
                          ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                          : const Icon(
                            Icons.send_rounded,
                            size: 28,
                            color: Color(0xFFFFFFFF),
                          ),
                  label: Text(
                    isSubmitting
                        ? "جاري الإرسال..."
                        : "إرسال الاستبيان وتأكيد الحجز",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    elevation: 12,
                    shadowColor: const Color(0x7A3A3A3A).withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // الـ Widgets الجديدة
  Widget _buildModernSection({
    required String title,
    required IconData icon,
    required LinearGradient gradient,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildCleanQuestionCard({
    required String question,
    required String example,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // السؤال
          Text(
            question,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF11699C),
            ),
          ),
          const SizedBox(height: 8),

          // المثال
          Text(
            example,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),

          // الحقل
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF8FBFF),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE3EEFF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFFE3EEFF),
                  width: 2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Color(0xFF11699C),
                  width: 2.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernEditableSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Map<String, String>> items,
    required String Function(Map<String, String>) itemBuilder,
    required VoidCallback onAdd,
    required void Function(int) onRemove,
    required String emptyText,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0x9411699C),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onAdd,
                icon: Icon(Icons.add_circle_rounded, color: color, size: 36),
              ),
            ],
          ),
          const Divider(height: 30),
          items.isEmpty
              ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  emptyText,
                  style: TextStyle(color: Colors.grey[600], fontSize: 15),
                ),
              )
              : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (ctx, i) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    color: Color(0xFFFFFFFF),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      title: Text(
                        itemBuilder(items[i]),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_forever_rounded,
                          color: Colors.red,
                        ),
                        onPressed: () => onRemove(i),
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }

  // Dialogs
  void _showAddDiseaseDialog() {
    final nameController = TextEditingController();
    String status = 'chronic';

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text("إضافة مرض"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "اسم المرض"),
                ),
                DropdownButtonFormField<String>(
                  value: status,
                  items: const [
                    DropdownMenuItem(value: "chronic", child: Text("مزمن")),
                    DropdownMenuItem(
                      value: "active",
                      child: Text("نشط حالياً"),
                    ),
                  ],
                  onChanged: (v) => status = v!,
                  decoration: const InputDecoration(labelText: "الحالة"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "إلغاء",
                  style: TextStyle(color: Colors.black),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.trim().isNotEmpty) {
                    setState(() {
                      diseases.add({
                        'disease_name': nameController.text.trim(),
                        'status': status,
                      });
                    });
                    Navigator.pop(ctx);
                  }
                },
                child: const Text(
                  "إضافة",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
    );
  }

  void _showAddMedicationDialog() {
    final name = TextEditingController();
    final dose = TextEditingController();
    final frequency = TextEditingController();
    final duration = TextEditingController();
    final notes = TextEditingController();

    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            title: const Text("إضافة دواء"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(labelText: "اسم الدواء"),
                  ),
                  TextField(
                    controller: dose,
                    decoration: const InputDecoration(
                      labelText: "الجرعة (مثل: 500mg)",
                    ),
                  ),
                  TextField(
                    controller: frequency,
                    decoration: const InputDecoration(
                      labelText: "التكرار (مثل: مرة يومياً)",
                    ),
                  ),
                  TextField(
                    controller: duration,
                    decoration: const InputDecoration(
                      labelText: "المدة (اختياري)",
                    ),
                  ),
                  TextField(
                    controller: notes,
                    decoration: const InputDecoration(
                      labelText: "ملاحظات (اختياري)",
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "إلغاء",
                  style: TextStyle(color: Colors.black),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (name.text.trim().isNotEmpty) {
                    setState(() {
                      medications.add({
                        'medication_name': name.text.trim(),
                        'dose': dose.text.trim(),
                        'frequency': frequency.text.trim(),
                        'duration': duration.text.trim(),
                        'patient_notes': notes.text.trim(),
                      });
                    });
                    Navigator.pop(ctx);
                  }
                },
                child: const Text(
                  "إضافة",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    smokingController.dispose();
    caffeineController.dispose();
    exerciseController.dispose();
    sleepController.dispose();
    notesController.dispose();
    super.dispose();
  }
}
