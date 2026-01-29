import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/cart/providers/cart_provider.dart';
import 'package:g_project/features/home/providers/home_provider.dart';
import 'package:g_project/features/home/screens/clinics_screen.dart';
import 'package:g_project/features/home/screens/home_screen.dart';
import 'package:g_project/features/home/screens/lab_screen.dart';
import 'package:g_project/features/home/screens/pharmacy_screen.dart';
import 'package:g_project/features/home/screens/services_screen.dart';
import 'package:g_project/features/account/account.dart';
import 'package:g_project/features/notification/notification_screen.dart';
import 'package:g_project/features/notification/notificationProvider.dart';

import 'package:g_project/features/cart/screens/cart_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeLayout extends ConsumerStatefulWidget {
  const HomeLayout({super.key});

  @override
  ConsumerState<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends ConsumerState<HomeLayout> {
  late final PageController _pageController;

  final pages = const [
    PharmacyScreen(),
    LabScreen(),
    HomeScreen(),
    ServicesScreen(),
    ClinicsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    getProfileImage();
    final currentIndex = ref.read(bottomNavIndexProvider);

    _pageController = PageController(initialPage: currentIndex);
  }

  String profileImage = "";

  getProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path') ?? "";
    setState(() {
      profileImage = path;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(bottomNavIndexProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
        ),
        backgroundColor: Colors.transparent,
        title: Transform.scale(
          scale: 1,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AccountScreen()),
                  );
                  // await loadProfileImage();
                },
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFF11699C),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundImage:
                        profileImage.isEmpty
                            ? AssetImage(AppImages.profileIcon) as ImageProvider
                            : FileImage(File(profileImage)),
                  ),
                ),
              ),
              Row(
                children: [
                  if (currentIndex == 0)
                    GestureDetector(
                      onTap: () async {
                        // عند الفتح نخلي الحالة "تمت المشاهدة"
                        ref.read(isCartViewedProvider.notifier).state = true;
                        // تصفير عدد المنتجات الجديدة عند فتح العربة
                        ref.read(newItemsCountProvider.notifier).state = 0;

                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CartScreen()),
                        );

                        // لما ترجعي من العربة، ممكن ترجعي الحالة لو حبيتي
                        // ref.read(isCartViewedProvider.notifier).state = false;
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Color(0xFF11699C),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shopping_cart,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: -2,
                            child: Consumer(
                              builder: (context, ref, _) {
                                final newCount = ref.watch(
                                  newItemsCountProvider,
                                );
                                final isViewed = ref.watch(
                                  isCartViewedProvider,
                                );

                                if (isViewed || newCount == 0) {
                                  return const SizedBox.shrink();
                                }

                                return Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    "$newCount",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(width: 10),
                  Consumer(
                    builder: (context, ref, child) {
                      final unreadCount = ref.watch(
                        notificationProvider.select(
                          (state) => state.unreadCount,
                        ),
                      );

                      // أضيفي animation بسيط لما يزيد العدد
                      return GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );

                          // بعد الرجوع حمّلي الإشعارات من جديد
                          ref
                              .read(notificationProvider.notifier)
                              .loadNotifications();
                        },

                        child: Container(
                          padding: const EdgeInsets.all(11),
                          decoration: const BoxDecoration(
                            color: Color(0xFF11699C),
                            shape: BoxShape.circle,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Icon(
                                FontAwesomeIcons.bell,
                                color: Colors.white,
                                size: 25,
                              ),

                              // Badge متحرك وجميل
                              if (unreadCount > 0)
                                Positioned(
                                  right: -4,
                                  top: -4,
                                  child: AnimatedScale(
                                    scale: unreadCount > 0 ? 1.0 : 0.0,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.elasticOut,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 20,
                                        minHeight: 20,
                                      ),
                                      child: Text(
                                        unreadCount > 99
                                            ? '99+'
                                            : '$unreadCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  // const SizedBox(width: 5),
                  // Container(
                  //   padding: const EdgeInsets.all(10),
                  //   decoration: const BoxDecoration(
                  //     color: Color(0xFF11699C),
                  //     shape: BoxShape.circle,
                  //   ),
                  //   child: const Icon(
                  //     Icons.chat_rounded,
                  //     color: Color(0xFFFFFFFF),
                  //     size: 22,
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            ref.read(bottomNavIndexProvider.notifier).state = index;
          },
          children: pages,
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 15, right: 25, left: 25),
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(100),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (i) {
              final icons = [
                FontAwesomeIcons.pills,
                FontAwesomeIcons.microscope,
                FontAwesomeIcons.hospital,
                FontAwesomeIcons.handHoldingMedical,
                FontAwesomeIcons.stethoscope,
              ];
              final isSelected = currentIndex == i;
              return GestureDetector(
                onTap: () {
                  ref.read(bottomNavIndexProvider.notifier).state = i;
                  _pageController.animateToPage(
                    i,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: isSelected ? 55 : 50,
                  height: isSelected ? 55 : 50,
                  padding: const EdgeInsets.all(0),
                  margin: const EdgeInsets.all(0),
                  decoration: BoxDecoration(
                    color:
                        isSelected
                            ? const Color(0xFF11699C)
                            : Colors.transparent,
                    shape: BoxShape.circle,
                    boxShadow:
                        isSelected
                            ? [
                              const BoxShadow(
                                color: Colors.black26,
                                blurRadius: 12,
                              ),
                            ]
                            : [],
                  ),
                  child: Icon(
                    icons[i],
                    color:
                        isSelected
                            ? const Color(0xFFFFFFFF)
                            : const Color(0xFF11699C),
                    size: 24,
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
