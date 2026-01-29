import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/screens/EnableBiometricScreen.dart';
import 'package:g_project/features/auth/screens/welcome_screen.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:g_project/features/history/booking_history_screen.dart';
import 'package:g_project/features/history/order_history_screen.dart';
import 'package:g_project/features/history/patient_history.dart';
import 'package:g_project/main.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  File? _profileImage;
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    requestPermission();
    loadProfileImage();
    loadUserDataFromPrefs();
  }

  void openBookingHistory() async {
    final _storage = StorageService();
    final token = await _storage.getToken(); // استدعاء await
    if (token == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("لم يتم العثور على التوكن")));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingHistoryScreen(token: token),
      ),
    );
  }

  Future<void> requestPermission() async {
    if (Platform.isAndroid) {
      if (await Permission.photos.isGranted ||
          await Permission.storage.isGranted) {
        return;
      }

      if (await Permission.photos.request().isGranted ||
          await Permission.storage.request().isGranted) {
        print("✅ صلاحية الصور تم منحها");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("يجب السماح للتطبيق بالوصول للصور"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final savedPath = '${appDir.path}/$fileName';

      final savedImage = await File(pickedFile.path).copy(savedPath);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', savedPath);

      setState(() {
        _profileImage = savedImage;
      });
    }
  }

  Future<void> loadUserDataFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final _storage = StorageService();

    final userJson = jsonDecode(await _storage.getUser() ?? '{}');

    if (userJson != null) {
      setState(() {
        userData = {
          "name": userJson["name"] ?? "N/A",
          "email": userJson["email"] ?? "N/A",
          "phone": userJson["phone"] ?? "N/A",
          "gender": userJson["gender"] ?? "N/A",
          "address": userJson["address"] ?? "N/A",
          "birth_date": userJson["date_of_birth"] ?? "N/A",
        };
        isLoading = false;
      });
    } else {
      setState(() {
        userData = {
          "name": "N/A",
          "email": "N/A",
          "phone": "N/A",
          "gender": "N/A",
          "address": "N/A",
          "birth_date": "N/A",
        };
        isLoading = false;
      });
    }
  }

  Future<void> logoutUser() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("تأكيد تسجيل الخروج"),
            content: const Text("هل أنت متأكد أنك تريد تسجيل الخروج؟"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  "إلغاء",
                  style: TextStyle(color: Color(0xFF11699C)),
                ),
              ),
              TextButton(
                onPressed:
                    () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => WelcomeScreen()),
                      (route) => false,
                    ),
                child: const Text(
                  "نعم",
                  style: TextStyle(color: Color(0xFF11699C)),
                ),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    final _storage = StorageService();
    final token = _storage.getToken();

    if (token == null) return;

    final response = await http.post(
      Uri.parse("http://back.stoneempireegypt.com/api/logout"),
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    // if (response.statusCode == 200) {
    await _storage.clearSession();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => WelcomeScreen()),
      );
    }
    // } else {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text("فشل تسجيل الخروج"),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    // }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder:
          (context, child) => Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              automaticallyImplyLeading: false,
              leading: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.cancel_sharp, color: Color(0xFF11699C)),
              ),
              title: const Text(
                'حسابي',
                style: TextStyle(
                  color: Color(0xFF11699C),
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
            ),
            body: Stack(
              children: [
                // خلفية بصورة
                Container(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AppImages.backgroundImage),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        children: [
                          SizedBox(height: 40),
                          GestureDetector(
                            onTap: _pickImage,
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 55.r,
                                  backgroundColor: Colors.grey[200],
                                  backgroundImage:
                                      _profileImage != null
                                          ? FileImage(_profileImage!)
                                          : const AssetImage(
                                                AppImages.profileIcon,
                                              )
                                              as ImageProvider,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    radius: 16.r,
                                    backgroundColor: Colors.white,
                                    child: const Icon(
                                      Icons.camera_alt,
                                      size: 18,
                                      color: Color(0xFF11699C),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                          Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            elevation: 3,
                            child: Padding(
                              padding: EdgeInsets.all(16.w),
                              child: Column(
                                children: [
                                  _buildInfoRow(
                                    Icons.person,
                                    "Name",
                                    userData!['name'],
                                  ),
                                  _buildInfoRow(
                                    Icons.email,
                                    "Email",
                                    userData!['email'],
                                  ),
                                  _buildInfoRow(
                                    Icons.phone,
                                    "Phone",
                                    userData!['phone'],
                                  ),
                                  _buildInfoRow(
                                    Icons.person_outline,
                                    "Gender",
                                    userData!['gender'],
                                  ),
                                  _buildInfoRow(
                                    Icons.location_on,
                                    "Address",
                                    userData!['address'],
                                  ),
                                  _buildInfoRow(
                                    Icons.calendar_today,
                                    "Birth Date",
                                    userData!['birth_date'],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),
                          _buildSectionTile(
                            icon: Icons.medical_services_outlined,
                            title: "السجل الطبي",
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MedicalDataPage(),
                                  ),
                                ),
                          ),
                          _buildSectionTile(
                            icon: Icons.credit_card,
                            title: "عمليات الدفع",
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OrderHistoryScreen(),
                                  ),
                                ),
                          ),
                          _buildSectionTile(
                            icon: Icons.event_available,
                            title: "عمليات الحجز",
                            onTap: openBookingHistory,
                          ),
                          _buildSectionTile(
                            icon: Icons.logout,
                            title: "تسجيل خروج",
                            onTap: logoutUser,
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Color(0xFFDD8330), size: 22),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF11699C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      elevation: 2,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      child: ListTile(
        leading: Icon(icon, color: Color(0xFFDD8330)),
        title: Text(
          title,
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }
}

class MedicalHistoryScreen extends StatelessWidget {
  const MedicalHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('السجل الطبي')),
      body: const Center(child: Text('هنا السجل الطبي')),
    );
  }
}
