import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/laboratory/dataoldlab.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class LabScreen extends StatefulWidget {
  const LabScreen({super.key});

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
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
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: Colors.white,
            extendBody: true,
            body: Stack(
              children: [
                Column(
                  children: [
                    SizedBox(height: 90.h),
                    Center(
                      child: Image.asset(
                        AppImages.lab,
                        width: 110,
                        height: 110,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Center(
                      child: Text(
                        'المعمل',
                        style: TextStyle(
                          fontSize: 27.sp,
                          color: Color(0xFF11699C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                    Center(
                      child: Card(
                        color: Colors.white,
                        elevation: 9,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            20,
                          ), // 👈 نفس القوس
                          side: const BorderSide(
                            color: Color(0xFF8C8C8C), // 👈 نفس اللون
                            width: 1.2,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => PreviousLabResultsScreen(),
                              ),
                            );
                          },
                          child: SizedBox(
                            width: 220, // العرض ثابت
                            height: 50, // الطول ثابت => كارد مربع
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "الأطلاع على النتائج",
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF11699C),
                                  ),
                                ),

                                const SizedBox(width: 5),
                                Icon(
                                  Icons.receipt,
                                  size: 28,
                                  color: Color(0xFFE07930),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
