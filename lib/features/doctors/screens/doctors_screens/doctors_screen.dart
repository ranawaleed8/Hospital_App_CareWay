import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:g_project/features/doctors/models/doctor_model.dart';
import 'package:g_project/features/doctors/screens/doctors_screens/doctor_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart'; // إضافة import لـ SharedPreferences

class DoctorsScreen extends StatefulWidget {
  final int departmentId; // رقم العيادة (القسم)

  const DoctorsScreen({super.key, required this.departmentId});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  DoctorType selectedFilter = DoctorType.all;
  TextEditingController searchController = TextEditingController();

  List<Doctor> doctors = [];
  bool isLoading = true;

  String normalizeArabic(String text) {
    return text
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim();
  }

  List<Doctor> get filteredDoctors {
    String query = normalizeArabic(searchController.text.toLowerCase());
    return doctors.where((doc) {
      bool matchesType =
          selectedFilter == DoctorType.all || doc.type == selectedFilter;
      bool matchesSearch =
          query.isEmpty ||
          normalizeArabic(doc.name.toLowerCase()).contains(query) ||
          normalizeArabic(doc.title.toLowerCase()).contains(query);
      return matchesType && matchesSearch;
    }).toList();
  }

  Future<void> fetchDoctorsFromApi() async {
    try {
      setState(() => isLoading = true);
      final _storage = StorageService();
      final token = await _storage.getToken();

      print("Token: $token"); // طباعة الـ token للتحقق

      if (token == null || token.isEmpty) {
        print("Error: No token found or token is empty");
        throw Exception("لا يوجد توكن للمصادقة");
      }

      final response = await http.get(
        Uri.parse(
          'http://back.stoneempireegypt.com/api/departments/${widget.departmentId}',
        ),
        headers: {
          'Authorization': 'Bearer $token', // إضافة الـ token في رأس الطلب
          'Accept': 'application/json', // لضمان قبول استجابة JSON
        },
      );

      print("Response status: ${response.statusCode}"); // طباعة حالة الاستجابة
      print("Response body: ${response.body}"); // طباعة جسم الاستجابة

      if (response.statusCode == 200) {
        final data = json.decode(response.body); // Map<String, dynamic>
        final List<dynamic> doctorsJson = data["doctors"];
        print("Fetched doctors: $doctorsJson"); // طباعة بيانات الأطباء

        setState(() {
          doctors =
              doctorsJson.map((jsonDoc) {
                DoctorType docType;
                switch (jsonDoc["degree"]) {
                  case "اخصائي":
                    docType = DoctorType.specialist;
                    break;
                  case "استشاري":
                    docType = DoctorType.consultant;
                    break;
                  case "استاذ دكتور":
                    docType = DoctorType.professor;
                    break;
                  default:
                    docType = DoctorType.all;
                }

                return Doctor(
                  id: jsonDoc["id"].toString(),
                  name: jsonDoc["name"] ?? "",
                  title: jsonDoc["degree"] ?? "",
                  type: docType,
                  price: double.tryParse(jsonDoc["price"].toString()) ?? 0,
                  avatarUrl: jsonDoc["image_url"] ?? "",

                  rating:
                      double.tryParse(jsonDoc['rate']?.toString() ?? '0') ?? 0,

                  ratingCount: (jsonDoc["reviews"] as List?)?.length ?? 0,
                  departmentId: widget.departmentId.toString(),
                  schedule:
                      (jsonDoc["available_appointments"] as List?)?.map((a) {
                        final int capacity =
                            int.tryParse(a['capacity']?.toString() ?? '0') ?? 0;
                        final int bookedCount =
                            int.tryParse(
                              a['booked_count']?.toString() ?? '0',
                            ) ??
                            0;
                        final bool hasAvailableSlots = bookedCount < capacity;

                        final start = a['start_time']?.toString() ?? '';
                        final end = a['end_time']?.toString() ?? '';

                        return ScheduleDay(
                          id: a['id'].toString(),
                          label: a['day_of_week'] ?? '',
                          startTime: start,
                          endTime: end,
                          capacity: capacity,
                          bookedCount: bookedCount,
                          remainingSlots: (capacity - bookedCount).clamp(
                            0,
                            capacity,
                          ),
                          isRecurring: a['is_recurring']?.toString() == '1',
                        );
                      }).toList() ??
                      [],
                  reviews:
                      (jsonDoc["reviews"] as List?)
                          ?.map(
                            (r) => Review(
                              author: r['user_id'] ?? '',
                              rating: double.tryParse(r['rate'] ?? '0') ?? 0,
                              text: r['comment'] ?? '',
                              date: DateTime.parse(r['created_at']),
                            ),
                          )
                          .toList() ??
                      [],
                  description: jsonDoc["description"],
                  phone: jsonDoc["phone"],
                );
              }).toList();
        });
        print("Doctors loaded: ${doctors.length}");
      } else {
        print("Failed to load doctors: ${response.statusCode}");
        throw Exception("فشل تحميل البيانات: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching doctors: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void navigateToDoctorDetails(Doctor doctor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DoctorDetailsScreen(doctor: doctor),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchDoctorsFromApi();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          elevation: 0.8,
          backgroundColor: AppColors.primary,
          automaticallyImplyLeading: false,
          centerTitle: true,
          title: const Text(
            'الأطباء',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.cancel_sharp, color: Colors.white, size: 30),
            ),
          ],
        ),
        body:
            isLoading
                ? Center(child: CircularProgressIndicator())
                : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 15),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 20,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.textDark.withOpacity(0.7),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: TextFormField(
                              controller: searchController,
                              textAlign: TextAlign.right,
                              decoration: InputDecoration(
                                hintText: "ابحث هنا....",
                                hintStyle: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15.sp,
                                  color: AppColors.textLight,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30.r),
                                  borderSide: BorderSide.none,
                                ),
                                suffixIcon:
                                    searchController.text.isEmpty
                                        ? null
                                        : IconButton(
                                          icon: Icon(
                                            Icons.cancel_sharp,
                                            color: AppColors.primary,
                                          ),
                                          onPressed: () {
                                            searchController.clear();
                                            setState(() {});
                                          },
                                        ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppColors.primary,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {});
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 30),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _filterButton('الكل', DoctorType.all),
                              SizedBox(width: 8),
                              _filterButton('أخصائي', DoctorType.specialist),
                              SizedBox(width: 8),
                              _filterButton('استشاري', DoctorType.consultant),
                              SizedBox(width: 8),
                              _filterButton(
                                'أستاذ جامعي',
                                DoctorType.professor,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: fetchDoctorsFromApi,
                            child:
                                filteredDoctors.isEmpty
                                    ? Center(
                                      child: Text(
                                        "لا يوجد أطباء متاحين أو فشل تحميل البيانات",
                                      ),
                                    )
                                    : ListView.builder(
                                      itemCount: filteredDoctors.length,
                                      itemBuilder: (context, index) {
                                        return _doctorCard(
                                          filteredDoctors[index],
                                        );
                                      },
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _filterButton(String label, DoctorType type) {
    final bool isSelected = selectedFilter == type;
    return InkWell(
      onTap: () {
        setState(() => selectedFilter = type);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 17, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF11699C) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Color(0xFF11699C)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Color(0xFFFFFFFF) : Color(0xFF11699C),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _doctorCard(Doctor doc) {
    bool toggle = true;
    final bool isFull = doc.schedule.every((day) => !day.hasAvailableSlots);

    return StatefulBuilder(
      builder: (context, setState) {
        // الانيميشن يتغير كل ثانية
        Future.doWhile(() async {
          await Future.delayed(Duration(seconds: 1));
          if (context.mounted) setState(() => toggle = !toggle);
          return context.mounted;
        });

        return Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
          child: Stack(
            children: [
              Card(
                color: Color(0xFFFFFFFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 9,
                shadowColor: AppColors.primary.withOpacity(0.25),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(doc.avatarUrl),
                        backgroundColor: Colors.grey.shade200,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.name,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              doc.title,
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.textLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 6),
                            starRow(doc.rating, size: 20),

                            SizedBox(height: 6),
                            Text(
                              "الكشف: ${doc.price.toInt()} جنيه",
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // الزر العائم مع سهم متحرك
              Positioned(
                bottom: 12,
                right: 12,
                child: ElevatedButton.icon(
                  onPressed: () => navigateToDoctorDetails(doc),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    elevation: 4,
                  ),
                  icon: AnimatedSwitcher(
                    duration: Duration(milliseconds: 400),
                    transitionBuilder:
                        (child, anim) => SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(toggle ? -0.5 : 0.5, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                    child: Icon(
                      toggle
                          ? Icons.keyboard_arrow_left_outlined
                          : Icons.keyboard_arrow_left_outlined,
                      key: ValueKey(toggle),
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  label: Icon(
                    Icons.event_available,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget starRow(double rating, {double size = 20}) {
  final full = rating.floor();
  final hasHalf = (rating - full) >= 0.5;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) {
      if (i < full) {
        return Icon(Icons.star, size: size, color: AppColors.accent);
      }
      if (i == full && hasHalf) {
        return Icon(Icons.star_half, size: size, color: AppColors.accent);
      }
      return Icon(Icons.star_border, size: size, color: AppColors.accent);
    }),
  );
}
