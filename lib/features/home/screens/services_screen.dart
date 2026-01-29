import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'dart:io';
import 'package:g_project/features/home/widgets/serbot.dart';
import 'package:g_project/features/services_screens/ChildAllergiesGuidePage.dart';
import 'package:g_project/features/services_screens/HeartRateCalculatorPage.dart';
import 'package:g_project/features/services_screens/FirstAidGuidePage.dart';
import 'package:g_project/features/services_screens/VaccinationSchedulePage.dart';
import 'package:g_project/features/services_screens/DueDateCalculatorPage.dart';
import 'package:g_project/features/services_screens/MedicineDosagePage.dart';
import 'package:g_project/features/services_screens/WaterCalculatorPage.dart';
import 'package:g_project/features/services_screens/BloodPressureTablePage.dart';
import 'package:g_project/features/services_screens/VitaminsMineralsGuidePage.dart';
import 'package:g_project/features/services_screens/SleepSchedulePage.dart';
import 'package:g_project/features/services_screens/ChildBMICalculatorPage.dart';
import 'package:g_project/features/services_screens/PregnancyFoodGuidePage.dart';
import 'package:g_project/features/services_screens/DrugInteractionsPage.dart';
import 'package:g_project/features/services_screens/GestationalDiabetesPage.dart';
import 'package:g_project/features/services_screens/InfantGrowthTablePage.dart';
import 'package:g_project/features/services_screens/CommonSymptomsGuidePage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    loadProfileImage();
  }

  Future<void> loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString('profile_image_path');
    if (savedPath != null && File(savedPath).existsSync()) {
      setState(() {
        _profileImage = File(savedPath);
      });
    }
  }

  PageRouteBuilder animatedRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.1),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Grid من الكروت
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 18.h,
                  crossAxisSpacing: 18.w,
                  childAspectRatio: 1.1,
                  children: [
                    serviceCard(
                      'احسب ضربات القلب',
                      Icons.favorite,
                      Colors.red.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(HeartRateCalculatorPage()),
                      ),
                    ),
                    serviceCard(
                      'جدول النوم',
                      Icons.bedtime,
                      Colors.indigo.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(SleepSchedulePage()),
                      ),
                    ),
                    serviceCard(
                      'جرعات الأدوية',
                      Icons.medication,
                      Color(0xFF134188),
                      () => Navigator.push(
                        context,
                        animatedRoute(MedicineDosagePage()),
                      ),
                    ),
                    serviceCard(
                      'حساسية الأطفال',
                      Icons.sick,
                      Color(0xFFC99494),
                      () => Navigator.push(
                        context,
                        animatedRoute(ChildAllergiesGuidePage()),
                      ),
                    ),

                    serviceCard(
                      'الإسعافات الأولية',
                      Icons.local_hospital,
                      Color(0xFFE17249),
                      () => Navigator.push(
                        context,
                        animatedRoute(FirstAidGuidePage()),
                      ),
                    ),

                    serviceCard(
                      'الفيتامينات والمعادن',
                      Icons.eco,
                      Colors.green.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(VitaminsMineralsGuidePage()),
                      ),
                    ),
                    serviceCard(
                      'كمية المياه',
                      Icons.local_drink,
                      Colors.cyan.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(WaterCalculatorPage()),
                      ),
                    ),
                    serviceCard(
                      'موعد الولادة',
                      Icons.pregnant_woman,
                      Colors.pink.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(DueDateCalculatorPage()),
                      ),
                    ),

                    serviceCard(
                      'جدول التطعيمات',
                      Icons.vaccines,
                      Colors.green.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(VaccinationSchedulePage()),
                      ),
                    ),

                    serviceCard(
                      'BMI للأطفال',
                      Icons.child_care,
                      Colors.purple.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(ChildBMICalculatorPage()),
                      ),
                    ),
                    serviceCard(
                      'أكل الحامل',
                      Icons.food_bank,
                      Colors.pink.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(PregnancyFoodGuidePage()),
                      ),
                    ),
                    serviceCard(
                      'تفاعلات الأدوية',
                      Icons.warning,
                      Colors.red.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(DrugInteractionsPage()),
                      ),
                    ),

                    serviceCard(
                      'سكر الحمل',
                      Icons.monitor_weight,
                      Colors.orange.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(GestationalDiabetesPage()),
                      ),
                    ),
                    serviceCard(
                      'ضغط الدم',
                      Icons.bloodtype,
                      Colors.red.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(BloodPressureTablePage()),
                      ),
                    ),
                    serviceCard(
                      'نمو الرضيع',
                      Icons.baby_changing_station,
                      Colors.blue.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(InfantGrowthTablePage()),
                      ),
                    ),

                    serviceCard(
                      'أعراض الأمراض الشائعة',
                      Icons.emergency,
                      Colors.red.shade900,
                      () => Navigator.push(
                        context,
                        animatedRoute(CommonSymptomsGuidePage()),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // كرت الخدمة الجميل
  Widget serviceCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Card(
        elevation: 9,
        color: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 32.r,
              backgroundColor: color.withOpacity(0.08),
              child: Icon(icon, size: 36.r, color: color),
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
