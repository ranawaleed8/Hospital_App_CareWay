import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/home/screens/all_services_screen.dart';
import 'package:g_project/features/home/widgets/card_icon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ServiceItem {
  final String imageUrl;
  final String title;
  final String description;

  ServiceItem({
    required this.imageUrl,
    required this.title,
    required this.description,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      imageUrl: json['image_url'] ?? '',
      title: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _profileImage;
  List<ServiceItem> allItems = [];
  List<String> hospitalImages = [];
  List<Map<String, String>> articles = [];
  List<Map<String, String>> healthStats = [];

  @override
  void initState() {
    super.initState();
    loadProfileImage();
    fetchData();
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

  bool isLoading = true;

  Future<void> fetchData() async {
    setState(() => isLoading = true);
    try {
      final results = await Future.wait([
        fetchHospitalImages(),
        fetchMedicalArticles(),
        fetchHealthStats(),
        fetchServices(),
      ]);

      hospitalImages = results[0] as List<String>;
      articles = results[1] as List<Map<String, String>>;
      healthStats = results[2] as List<Map<String, String>>;
      allItems = results[3] as List<ServiceItem>;
    } catch (e) {
      debugPrint('Error fetching data: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<List<ServiceItem>> fetchServices() async {
    final response = await http.get(
      Uri.parse('http://back.stoneempireegypt.com/api/services/'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      return data.map((e) => ServiceItem.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load services');
    }
  }

  Future<List<String>> fetchHospitalImages() async {
    try {
      final response = await http.get(
        Uri.parse('http://back.stoneempireegypt.com/api/gallery'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'] as List;
        return data.map((e) => e['url'] as String).toList();
      } else {
        throw Exception(
          'Failed to load hospital images: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching hospital images: $e');
    }
  }

  Future<List<Map<String, String>>> fetchMedicalArticles() async {
    final response = await http.get(
      Uri.parse('http://back.stoneempireegypt.com/api/medical-articles'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data
          .map(
            (e) => {
              "title": e['title'].toString(),
              "link": e['url'].toString(),
            },
          )
          .toList();
    } else {
      throw Exception('Failed to load articles');
    }
  }

  Future<List<Map<String, String>>> fetchHealthStats() async {
    final response = await http.get(
      Uri.parse('http://back.stoneempireegypt.com/api/health-statistics'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data
          .map(
            (e) => {
              "name": e['name'].toString(),
              "number": e['number'].toString(),
            },
          )
          .toList();
    } else {
      throw Exception('Failed to load health statistics');
    }
  }

  void _showServiceDialog(ServiceItem item) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Color(0xFF11699C),
                          size: 28,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        item.imageUrl,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF11699C),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      item.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(opacity: anim1.value, child: child),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Container(
      width: 135,
      height: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF11699C),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHospitalImages(List<String> hospitalImages) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 200,
        autoPlay: true,
        enlargeCenterPage: true,
        viewportFraction: 0.8,
      ),
      items:
          hospitalImages.map((url) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            );
          }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF11699C)),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Center(
                    child: Text(
                      'Care Way',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 40,
                        color: Color(0xFF11699C),
                        fontFamily: 'Bungee',
                      ),
                    ),
                  ),
                  Center(
                    child: Image.asset(
                      AppImages.logo,
                      width: 110,
                      height: 90,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              hospitalImages.isEmpty
                  ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF11699C)),
                  )
                  : buildHospitalImages(hospitalImages),
              const SizedBox(height: 30),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 15,
                crossAxisSpacing: 10,
                children: const [
                  ActionCardButton(
                    type: ActionType.call,
                    value: "123456",
                    color: Color(0xFF69DE62),
                  ),
                  ActionCardButton(
                    type: ActionType.map,
                    value: "https://maps.app.goo.gl/DaYrM9fqZMSDiRyK7",
                    color: Colors.red,
                  ),
                  ActionCardButton(
                    type: ActionType.email,
                    value: "test@example.com",
                    subject: "استفسار",
                    body: "السلام عليكم، لدي سؤال بخصوص ...",
                    color: Colors.blue,
                  ),
                  ActionCardButton(
                    type: ActionType.emergency,
                    value: "1234",
                    color: Colors.redAccent,
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    ' الخدمات :',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFE07930),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AllServicesScreen(allItems: allItems),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      backgroundColor: const Color(0xFFFFFFFF).withOpacity(0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(
                          color: Color(0xFFE07930),
                          width: 1.2,
                        ),
                      ),
                    ),
                    child: const Text(
                      "عرض الكل",
                      style: TextStyle(
                        color: Color(0xFF11699C),
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allItems.length > 2 ? 2 : allItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemBuilder: (context, index) {
                  final item = allItems[index];
                  return GestureDetector(
                    onTap: () => _showServiceDialog(item),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipOval(
                          child: Image.network(
                            item.imageUrl,
                            width: 130,
                            height: 130,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Container(
                          width: 105,
                          height: 105,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF135070).withOpacity(0.4),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "مقالات طبية :",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFE07930),
                    ),
                  ),
                  const SizedBox(height: 15),
                  articles.isEmpty
                      ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF11699C),
                        ),
                      )
                      : SizedBox(
                        height: 170,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: articles.length,
                          itemBuilder: (context, index) {
                            final article = articles[index];
                            return GestureDetector(
                              onTap: () async {
                                final url = Uri.parse(article["link"]!);
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              },

                              child: Container(
                                width: 240,
                                margin: const EdgeInsets.only(right: 15),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFBFCEDC),
                                      Color(0xFF094260),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.15),
                                      blurRadius: 6,
                                      offset: const Offset(2, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // أيقونة المقال
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.health_and_safety,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    // عنوان المقال
                                    Expanded(
                                      child: Text(
                                        article["title"]!,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // زر قراءة المزيد
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: const [
                                        Text(
                                          "اقرأ المزيد",
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        SizedBox(width: 6),
                                        Icon(
                                          Icons.arrow_forward_ios,
                                          color: Colors.white70,
                                          size: 14,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  const Text(
                    "الإحصائيات الصحية :",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFE07930),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ...healthStats.map((stat) {
                          int index = healthStats.indexOf(stat);
                          return Padding(
                            padding: EdgeInsets.only(
                              right:
                                  index == healthStats.length
                                      ? 0
                                      : 14.w, // مسافة بين العناصر
                            ),
                            child: _buildStatCard(
                              stat["name"]!,
                              stat["number"]!,
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              // المقالات والإحصائيات تظل كما هي
              // ... نفس كود المقالات والإحصائيات الموجود في الأصل
            ],
          ),
        ],
      ),
    );
  }
}
