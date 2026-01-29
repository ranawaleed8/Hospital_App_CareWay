import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:g_project/features/doctors/screens/booking_screens/medical_survey_page.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:g_project/features/history/booking_history_screen.dart';
import 'package:http/http.dart' as http;
import 'package:g_project/features/doctors/models/doctor_model.dart';
import 'dart:ui' as ui;
import 'package:intl/intl.dart';
import 'package:g_project/shared/services/toast_manager.dart';

class AppColors {
  static const primary = Color(0xFF11699C);
  static const accent = Color(0xFFE07930);
  static const bg = Color(0xFFF7F8FA);
  static const textDark = Color(0xFF1F2937);
  static const textLight = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
}

Widget starRow(double rating, {double size = 20}) {
  final full = rating.floor();
  final hasHalf = (rating - full) >= 0.5;

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) {
      if (i < full) {
        return Icon(
          Icons.star_rounded,
          size: size,
          color: Colors.deepOrange,
        ); // بيضاء
      }
      if (i == full && hasHalf) {
        return Icon(
          Icons.star_half_rounded,
          size: size,
          color: Colors.deepOrange,
        );
      }
      return Icon(
        Icons.star_outline_rounded,
        size: size,
        color: Colors.deepOrange.withOpacity(0.9),
      );
    }),
  );
}

class DoctorDetailsScreen extends StatefulWidget {
  final Doctor doctor;
  const DoctorDetailsScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  late Doctor currentDoctor;
  bool isLoading = true;
  String? errorMessage;
  List<Map<String, dynamic>> reviews = [];
  bool isReviewsLoading = true;

  @override
  void initState() {
    super.initState();
    currentDoctor = widget.doctor;
    fetchDoctorDetails();
    fetchReviews();
  }

  Future<void> fetchDoctorDetails() async {
    try {
      setState(() => isLoading = true);
      final _storage = StorageService();
      final token = await _storage.getToken();

      print("🔑 Token: ${token?.substring(0, 20)}...");
      print("🔗 جاري تحميل بيانات الدكتور: ${widget.doctor.id}");

      final response = await http
          .get(
            Uri.parse(
              'http://back.stoneempireegypt.com/api/doctors/${widget.doctor.id}',
            ),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 20));

      print("✅ Status Code: ${response.statusCode}");
      print(
        "📄 Response: ${response.body.length > 500 ? response.body.substring(0, 500) + "..." : response.body}",
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // === المواعيد (Safe) ===
        final List<ScheduleDay> schedule = [];
        if (data["available_appointments"] != null &&
            data["available_appointments"] is List) {
          schedule.addAll(
            (data["available_appointments"] as List).map<ScheduleDay>((appt) {
              final capacity =
                  int.tryParse(appt["capacity"]?.toString() ?? '0') ?? 0;
              final booked =
                  int.tryParse(appt["booked_count"]?.toString() ?? '0') ?? 0;

              return ScheduleDay(
                id: appt["id"]?.toString() ?? '',
                label: appt["day_of_week"] ?? 'غير محدد',
                startTime: appt["start_time"] ?? '',
                endTime: appt["end_time"] ?? '',
                capacity: capacity,
                bookedCount: booked,
                remainingSlots: capacity > booked ? capacity - booked : 0,
                isRecurring:
                    appt["is_recurring"] == 1 || appt["is_recurring"] == true,
              );
            }).toList(),
          );
        }

        // === التقييمات (Safe) ===
        final List<Review> reviewsList = [];
        if (data["reviews"] != null && data["reviews"] is List) {
          reviewsList.addAll(
            (data["reviews"] as List).map<Review>((r) {
              return Review(
                author: r["user"]?["name"]?.toString() ?? "زائر",
                rating: double.tryParse(r["rate"]?.toString() ?? "0") ?? 0,
                text: r["comment"]?.toString() ?? "",
                date:
                    DateTime.tryParse(r["created_at"]?.toString() ?? "") ??
                    DateTime.now(),
              );
            }).toList(),
          );
        }

        setState(() {
          currentDoctor = Doctor(
            id: data["id"].toString(),
            name: data["name"] ?? "دكتور",
            title: data["degree"] ?? "",
            type: _mapDegreeToDoctorType(data["degree"] ?? ""),
            price: double.tryParse(data["price"]?.toString() ?? "0") ?? 0,
            avatarUrl: data["image_url"] ?? "",
            rating:
                double.tryParse(
                  data["average_rate"]?.toString() ??
                      data["rate"]?.toString() ??
                      "0",
                ) ??
                0,
            ratingCount: reviewsList.length,
            departmentId: data["department_id"]?.toString() ?? "",
            schedule: schedule,
            reviews: reviewsList,
            description: data["description"],
            phone: data["phone"],
          );
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = "فشل تحميل بيانات الطبيب: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "حدث خطأ أثناء تحميل البيانات: $e";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<List<Map<String, dynamic>>> fetchReviews() async {
    try {
      final _storage = StorageService();
      final token = await _storage.getToken();

      final response = await http.get(
        Uri.parse(
          "http://back.stoneempireegypt.com/api/reviews/${widget.doctor.id}",
        ),
        headers: {
          "Accept": "application/json",
          if (token != null && token.isNotEmpty)
            "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body["success"] == true && body["data"] is List) {
          final fetchedReviews = List<Map<String, dynamic>>.from(body["data"]);
          setState(() => reviews = fetchedReviews);
          return fetchedReviews;
        } else {
          return [];
        }
      } else {
        print("fetchReviews failed: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("fetchReviews error: $e");
      return [];
    }
  }

  void _showAddReviewDialog() {
    double selectedRate = 0;
    TextEditingController commentController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setStateDialog) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  backgroundColor: Colors.white,
                  title: const Center(
                    child: Text(
                      "أضف تقييمك",
                      style: TextStyle(
                        color: Color(0xFF11699C),
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 8),
                        // 🌟 صف النجوم القابل للتفاعل
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            return IconButton(
                              icon: Icon(
                                index < selectedRate
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: Colors.deepOrange,
                                size: 32,
                              ),
                              onPressed:
                                  () => setStateDialog(
                                    () => selectedRate = index + 1.0,
                                  ),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        // 📝 صندوق التعليق
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                blurRadius: 5,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: commentController,
                            decoration: InputDecoration(
                              hintText: "اكتب رأيك هنا...",
                              contentPadding: const EdgeInsets.all(12),
                              border: InputBorder.none,
                            ),
                            maxLines: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  actionsAlignment: MainAxisAlignment.center,
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                      ),
                      child: const Text("إلغاء"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF11699C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 10,
                        ),
                      ),
                      onPressed: () {
                        if (selectedRate > 0 &&
                            commentController.text.isNotEmpty) {
                          submitReview(selectedRate, commentController.text);
                          Navigator.pop(context);
                        }
                      },
                      child: const Text(
                        "إرسال",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
          ),
    );
  }

  Future<void> submitReview(double rate, String comment) async {
    final _storage = StorageService();
    final token = await _storage.getToken();
    final userJson = await _storage.getUser();
    final userName = userJson != null ? json.decode(userJson)["name"] : "أنت";

    if (token == null || token.isEmpty) {
      ToastManager.showError("يرجى تسجيل الدخول أولاً");
      return;
    }

    final res = await http.post(
      Uri.parse("http://back.stoneempireegypt.com/api/reviews"),
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
      body: json.encode({
        "doctor_id": int.parse(widget.doctor.id),
        "rate": rate,
        "comment": comment,
      }),
    );

    print("📤 Status: ${res.statusCode}");
    print("📩 Body: ${res.body}");

    final data = jsonDecode(res.body);

    if (res.statusCode == 200 && data["success"] == true) {
      final _storage = StorageService();
      final userJson = await _storage.getUser();
      final userName = userJson != null ? json.decode(userJson)["name"] : "أنت";

      final newReview = {
        "id": data["data"]["id"],
        "doctor_id": data["data"]["doctor_id"],
        "user": {"name": userName},
        "rate": (data["data"]["rate"] as num).toDouble(),
        "comment": data["data"]["comment"],
        "created_at": data["data"]["created_at"],
      };

      // ✅ نضيف التقييم مباشرة في القائمة
      setState(() {
        reviews.insert(0, newReview);
      });

      ToastManager.showSuccess("✅ تم إضافة التقييم بنجاح");
    } else {
      ToastManager.showError(
        "❌ فشل في الإرسال: ${data["message"] ?? res.body}",
      );
    }
  }

  DoctorType _mapDegreeToDoctorType(String degree) {
    switch (degree) {
      case "اخصائي":
        return DoctorType.specialist;
      case "استشاري":
        return DoctorType.consultant;
      case "استاذ دكتور":
        return DoctorType.professor;
      case "استشارة الكترونية":
        return DoctorType.eConsult;
      default:
        return DoctorType.all;
    }
  }

  // String _formatTime(String time) {
  //   try {
  //     final dt = DateFormat("HH:mm:ss").parse(time);
  //     return DateFormat("hh:mm a").format(dt);
  //   } catch (e) {
  //     return time;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                ? Center(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
                : _DoctorContent(doctor: currentDoctor),
      ),
    );
  }
}

class _DoctorContent extends StatelessWidget {
  final Doctor doctor;
  const _DoctorContent({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _Header(doctor: doctor)),
        SliverToBoxAdapter(child: _InfoStrip(doctor: doctor)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverToBoxAdapter(
            child: _ScheduleSection(doctor: doctor, days: doctor.schedule),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          sliver: SliverToBoxAdapter(
            child: _ReviewsSection(
              doctor: doctor,
              reviews:
                  context
                      .findAncestorStateOfType<_DoctorDetailsScreenState>()!
                      .reviews,
              fetchReviews:
                  context
                      .findAncestorStateOfType<_DoctorDetailsScreenState>()!
                      .fetchReviews,
              onAddReview:
                  context
                      .findAncestorStateOfType<_DoctorDetailsScreenState>()!
                      ._showAddReviewDialog,
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final Doctor doctor;
  const _Header({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF11699C),
            Color(0xFF0D5474),
          ], // أزرق غامق نضيف بدل الأسود
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // أوطى شوية ومريح
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // زر الرجوع أنيق وصغير وفي المكان الصح
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 26,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),

              const SizedBox(height: 8),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // صورة الدكتور بحواف بيضاء ناعمة
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        doctor.avatarUrl,
                        width: 110,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => Container(
                              color: Colors.white,
                              child: const Icon(
                                Icons.person,
                                size: 60,
                                color: Color(0xFF11699C),
                              ),
                            ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 18),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 23,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 8),

                        starRow(doctor.rating, size: 21),

                        const SizedBox(height: 12),

                        Text(
                          doctor.description?.isNotEmpty == true
                              ? doctor.description!
                              : doctor.title,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                            height: 1.55,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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

class _InfoStrip extends StatelessWidget {
  final Doctor doctor;
  const _InfoStrip({required this.doctor});

  @override
  Widget build(BuildContext context) {
    Widget card(IconData icon, String title, String value) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF11699C), size: 24),
            const SizedBox(width: 16),

            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            Text(
              value,
              style: const TextStyle(
                color: Color(0xFF11699C),
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        SizedBox(height: 10),
        card(
          Icons.account_balance_wallet,
          "سعر الكشف",
          "${doctor.price.toInt()} ج.م",
        ),
        card(
          Icons.phone,
          "رقم الهاتف",
          doctor.phone?.isNotEmpty == true ? doctor.phone! : "غير متاح",
        ),
      ],
    );
  }
}

class _ScheduleSection extends StatelessWidget {
  final Doctor doctor; // ← أضف هذا
  final List<ScheduleDay> days;
  const _ScheduleSection({required this.doctor, required this.days});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "اختر ميعاد حجزك :",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF11699C),
          ),
        ),
        const SizedBox(height: 12),
        days.isEmpty
            ? const Center(
              child: Text(
                "لا توجد مواعيد متاحة حالياً",
                style: TextStyle(color: AppColors.textLight, fontSize: 16),
              ),
            )
            : SizedBox(
              height: 220,
              child: Directionality(
                textDirection:
                    ui.TextDirection.rtl, // يخلي الـ ListView يبدأ من اليمين
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  // إحذف الـ reverse: true من هنا
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  itemCount: days.length,
                  itemBuilder: (context, index) {
                    final day = days[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: _DayCard(day: day, doctor: doctor),
                    );
                  },
                ),
              ),
            ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final ScheduleDay day;
  final Doctor doctor;

  const _DayCard({required this.day, required this.doctor});
  String getArabicDay(String englishDay) {
    switch (englishDay.toLowerCase()) {
      case 'monday':
        return 'الإثنين';
      case 'tuesday':
        return 'الثلاثاء';
      case 'wednesday':
        return 'الأربعاء';
      case 'thursday':
        return 'الخميس';
      case 'friday':
        return 'الجمعة';
      case 'saturday':
        return 'السبت';
      case 'sunday':
        return 'الأحد';
      default:
        return englishDay; // لو جالك حاجة غريبة
    }
  }

  String formatTimeTo12Hour(String time24) {
    try {
      final DateFormat parser = DateFormat('HH:mm');
      final DateTime dateTime = parser.parse(time24);
      final String period = dateTime.hour < 12 ? 'صباحاً' : 'مساءً';
      return '${DateFormat('h:mm').format(dateTime)} $period';
    } catch (e) {
      return time24; // لو فيه أي مشكلة يرجع الوقت زي ما هو
    }
  }

  Future<void> bookAppointment(BuildContext context) async {
    final _storage = StorageService();
    final token = await _storage.getToken();
    if (token == null) return;

    // 1️⃣ أول دايلوج: ملء الاستبيان الطبي
    final bool? shouldContinue = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),

            title: const Row(
              children: [
                Icon(Icons.assignment_turned_in, color: Color(0xFF11699C)),
                SizedBox(width: 10),
                Text("الاستبيان الطبي مطلوب"),
              ],
            ),
            content: const Text(
              "لتأكيد الحجز، يرجى ملء الاستبيان الطبي الخاص بك أولاً.\nهل ترغب في ملئه الآن؟",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  "إلغاء",
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(
                  Icons.arrow_circle_left,
                  size: 18,
                  color: Colors.white,
                ),
                label: const Text(
                  "متابعة",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF11699C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
    );

    // لو المريض رفض ملء الاستبيان
    if (shouldContinue != true) return;

    // 2️⃣ نروح لصفحة الاستبيان
    final bool? surveySubmitted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                const MedicalSurveyScreen(), // الصفحة اللي عملناها قبل كده
      ),
    );

    // لو المريض رجع من غير ما يرسل الاستبيان
    if (surveySubmitted != true) {
      ToastManager.showSuccess("تم إلغاء الحجز لعدم إكمال الاستبيان");
      return;
    }

    // 3️⃣ الآن بعد ما أرسل الاستبيان → نسأله تأكيد الحجز النهائي
    final bool? finalConfirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            icon: const Icon(
              Icons.event_available,
              color: Colors.teal,
              size: 40,
            ),
            title: const Text("تأكيد الحجز النهائي"),
            content: Text(
              "اليوم: ${day.label}\n"
              "الوقت: ${day.startTime} - ${day.endTime}\n"
              "الدكتور: ${doctor.name}\n\n"
              "هل أنت متأكد من حجز هذا الموعد؟",
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  "إلغاء",
                  style: TextStyle(color: Colors.black),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "نعم، احجز الآن",
                  style: TextStyle(
                    color: Colors.white,
                  ), // ← غيرت اللون عشان يبان أحسن
                ),
              ),
            ],
          ),
    );

    // هنا الجزء المهم بعد الـ dialog
    if (finalConfirm == true) {
      // 1. هنا حطي كود الحجز الفعلي (API call للـ Laravel مثلاً)
      // مثال:
      // bool success = await bookAppointmentApi(doctorId: doctor.id, day: day, time: ...);

      // لو افترضنا إن الحجز نجح (success == true)
      bool success = true; // غيريها بالنتيجة الحقيقية بتاعتك

      if (success) {
        // 2. نعرض رسالة التأكيد
        await showDialog(
          context: context,
          barrierDismissible: false, // عشان ميقدرش يقفلها بالضغط بره
          builder:
              (context) => AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                backgroundColor: Colors.white,
                icon: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 60,
                ),
                title: const Text(
                  "تم تأكيد حجزك بنجاح!",
                  style: TextStyle(color: Colors.green),
                ),
                content: const Text(
                  "تم حجز الموعد بنجاح.\nتقدر تشوف تفاصيله في سجل الحجوزات.",
                  textAlign: TextAlign.center,
                ),
                actions: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      // 3. نروح على صفحة سجل الحجوزات
                      Navigator.pop(context); // نقفل الـ dialog ده
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => BookingHistoryScreen(token: token),
                        ),
                      );
                    },
                    child: const Text(
                      "سجل الحجوزات",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
        );
      } else {
        // لو الحجز فشل (اختياري)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("حصل خطأ أثناء الحجز، حاول تاني"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    if (finalConfirm != true) {
      ToastManager.showSuccess("تم إلغاء الحجز");
      return;
    }

    // 4️⃣ تحقق من عدم وجود حجز سابق (نفس الكود القديم)
    final existingResponse = await http.get(
      Uri.parse("http://back.stoneempireegypt.com/api/appointments/user"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );

    if (existingResponse.statusCode == 200) {
      final data = json.decode(existingResponse.body);
      if (data["success"] == true && data["data"] is List) {
        final alreadyBooked = (data["data"] as List).any(
          (appt) =>
              appt["doctor_id"].toString() == doctor.id.toString() &&
              appt["available_doctor_id"].toString() == day.id.toString() &&
              appt["status"] != "cancelled",
        );

        if (alreadyBooked) {
          ToastManager.showError("لقد قمت بحجز هذا الموعد مسبقًا");
          return;
        }
      }
    }

    // 5️⃣ تنفيذ الحجز الفعلي
    final response = await http.post(
      Uri.parse("http://back.stoneempireegypt.com/api/appointments"),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        "doctor_id": doctor.id,
        "available_doctor_id": day.id,
        "type": "clinic",
        "appointment_time": day.startTime,
      }),
    );

    print(
      "Booking Response: ${response.statusCode} ${response.body}",
    ); // مهم جدًا للديباج

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        response.body.isNotEmpty) {
      final data = json.decode(response.body);

      if (data['success'] == true) {
        // نجاح الحجز → رسالة فخمة
        if (!context.mounted) return;

        showGeneralDialog(
          context: context,
          barrierDismissible: true,
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, __, ___) => const SizedBox.shrink(),
          transitionBuilder: (context, a1, a2, child) {
            return Transform.scale(
              scale: Curves.easeOutBack.transform(a1.value),
              child: Opacity(
                opacity: a1.value,
                child: AlertDialog(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.teal,
                        size: 80,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "تم حجز الموعد بنجاح!",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "الدكتور: ${doctor.name}\nاليوم: ${getArabicDay(day.label)}\nالوقت: ${day.startTime} - ${day.endTime}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black87),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF11699C),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => BookingHistoryScreen(token: token),
                            ),
                          );
                        },
                        child: const Text(
                          "عرض سجل الحجوزات",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      } else {
        ToastManager.showError(
          "فشل الحجز: ${data['message'] ?? 'حدث خطأ غير متوقع'}",
        );
      }
    } else {
      // هنا بقى نعرض الرسالة الحقيقية من السيرفر
      String errorMsg = "فشل الاتصال بالخادم";
      try {
        final errorBody = json.decode(response.body);
        errorMsg = errorBody['message'] ?? errorMsg;
      } catch (_) {}

      ToastManager.showError("$errorMsg (كود: ${response.statusCode})");
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSlots = day.hasAvailableSlots;
    final bool isFull = !day.hasAvailableSlots;

    return Container(
      width: 160,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF11699C).withOpacity(0.2)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // خلفية الهيدر المتدرجة
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 50,
                decoration: const BoxDecoration(
                  color: Color(0xFF11699C),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                children: [
                  // اسم اليوم بالعربي
                  Text(
                    getArabicDay(day.label), // هنا الترجمة
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (hasSlots) ...[
                    // الوقت بصيغة 12 ساعة + صباحاً/مساءً
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF11699C).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 18,
                            color: Color(0xFF11699C),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            "${formatTimeTo12Hour(day.startTime)} : \n ${formatTimeTo12Hour(day.endTime)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF11699C),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // زر الحجز
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => bookAppointment(context),
                        icon: const Icon(
                          Icons.event_available,
                          size: 19,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "احجز الآن",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.withOpacity(0.9),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 10,
                          shadowColor: const Color(0xFF11699C).withOpacity(0.5),
                        ),
                      ),
                    ),
                  ] else ...[
                    // لا توجد مواعيد
                    Column(
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 35,
                          color: Colors.grey.shade400,
                        ),
                        Text(
                          "لا توجد حجوزات متاحة حالياً",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        // بادج ممتلئ
                        if (isFull)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.deepOrange.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.block,
                                  size: 15,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "ممتلئ",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewsSection extends StatefulWidget {
  final Doctor doctor;
  final List<Map<String, dynamic>> reviews;
  final VoidCallback onAddReview;
  final Future<void> Function() fetchReviews;

  const _ReviewsSection({
    required this.doctor,
    required this.reviews,
    required this.onAddReview,
    required this.fetchReviews,
  });

  @override
  State<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<_ReviewsSection> {
  List<Map<String, dynamic>> get localReviews => widget.reviews;
  bool isLoading = false;

  int visibleCount = 3;
  final int incrementCount = 5;

  @override
  void initState() {
    super.initState();
    if (3 < visibleCount) {
      visibleCount = localReviews.length.clamp(0, 3);
    }
  }

  void _loadMore() {
    setState(() {
      // نزود 5 كل مرة، أو نعرض الكل لو قربنا
      visibleCount = (visibleCount + incrementCount).clamp(
        0,
        localReviews.length,
      );
    });
  }

  void _collapse() {
    setState(() {
      visibleCount = 3; // نرجع للـ 3 الأساسيين
    });
  }

  // حساب متوسط التقييم
  double get averageRating {
    if (localReviews.isEmpty) return 0.0;
    final sum = localReviews.fold<double>(
      0,
      (prev, r) => prev + (double.tryParse(r["rate"].toString()) ?? 0),
    );
    return sum / localReviews.length;
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = visibleCount < localReviews.length;
    final displayedReviews = localReviews.take(visibleCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // العنوان الفخم
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Text(
                "تقييمات الزائرين",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.deepOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${averageRating.toStringAsFixed(1)} (${localReviews.length})",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: widget.onAddReview,
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF0D4F7A)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.add_comment_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),
        ),

        // حالة فارغة - رسالة جميلة
        if (localReviews.isEmpty && !isLoading)
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  size: 40,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  "كن أول من يقيّم الدكتور!",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "شارك تجربتك لمساعدة الآخرين",
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          )
        else
          // التعليقات مع أنيميشن ظهور متتالي
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: displayedReviews.length + (hasMore ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == displayedReviews.length) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder:
                          (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                      child:
                          visibleCount < localReviews.length
                              ? ElevatedButton.icon(
                                key: const ValueKey("more"),
                                onPressed: _loadMore,
                                icon: const Icon(
                                  Icons.expand_more_rounded,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  "عرض المزيد (${localReviews.length - visibleCount})",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                    vertical: 14,
                                  ),
                                  elevation: 10,
                                ),
                              )
                              : TextButton.icon(
                                key: const ValueKey("less"),
                                onPressed: _collapse,
                                icon: const Icon(
                                  Icons.expand_less_rounded,
                                  color: AppColors.primary,
                                ),
                                label: const Text(
                                  "إخفاء",
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                    ),
                  ),
                );
              }

              final review = displayedReviews[index];

              return TweenAnimationBuilder<double>(
                duration: Duration(milliseconds: 500 + (index * 100)),
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 50 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: _ReviewCard(
                  author: review["user"]["name"] ?? "زائر",
                  rating: double.tryParse(review["rate"].toString()) ?? 0.0,
                  text: review["comment"] ?? "",
                  date: review["created_at"].substring(0, 10),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String author;
  final double rating;
  final String text;
  final String date;

  const _ReviewCard({
    required this.author,
    required this.rating,
    required this.text,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Material(
        elevation: 9,
        borderRadius: BorderRadius.circular(20),
        shadowColor: Colors.black.withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.white, Color(0xFFF8FAFC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الجزء العلوي: الصورة + الاسم + التاريخ + النجوم
              // داخل كلاس _ReviewCard → استبدلي الـ ShaderMask بالكود ده:
              Row(
                children: [
                  // Avatar دائري
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary.withOpacity(0.15),
                    child: Text(
                      author.isNotEmpty ? author[0].toUpperCase() : "أ",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          author,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          date,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // نجوم ذهبية متدرجة بدون أي مشكلة كومبايل
                  ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        colors: [Color(0xFFE07930), Color(0xFFFFB800)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ).createShader(bounds);
                    },
                    child: starRow(
                      rating,
                      size: 22,
                    ), // النجوم بيضاء عشان الـ Shader يلونها
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // نص التعليق
              Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.grey[800],
                ),
              ),

              const SizedBox(height: 12),

              // خط رفيع أنيق في الأسفل (اختياري)
              Container(
                height: 3,
                width: 50,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
