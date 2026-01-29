// features/pharmacy/screens/pharmacy_screen.dart
import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/home/widgets/search_bar_widget.dart';
import 'package:g_project/features/ocr/screens/ocr_screen.dart';
import 'package:g_project/features/pharmacy/models/banner.dart';
import 'package:g_project/features/pharmacy/models/category.dart';
import 'package:g_project/features/pharmacy/models/product.dart';
import 'package:g_project/features/pharmacy/providers/pharmacy_providers.dart';
import 'package:g_project/features/pharmacy/screens/all_products_screen.dart';
import 'package:g_project/features/pharmacy/screens/search_products_screen.dart';
import 'package:g_project/features/pharmacy/widgets/product_card_widget.dart';
import 'package:g_project/features/history/order_history_screen.dart';
import 'package:g_project/features/pharmacy/screens/products_by_category.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class PharmacyScreen extends ConsumerStatefulWidget {
  const PharmacyScreen({super.key});

  @override
  ConsumerState<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends ConsumerState<PharmacyScreen> {
  List<Category> filteredCategories = [];
  File? _profileImage;
  int _currentBannerIndex = 0;
  late PageController _pageController;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    loadProfileImage();
  }

  void _startBannerAutoScroll(List<BannerModel> banners) {
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_pageController.hasClients && banners.isNotEmpty) {
        int nextPage = (_currentBannerIndex + 1) % banners.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _pageController.dispose();
    super.dispose();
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

  Widget _buildBannerSlider(List<BannerModel> banners) {
    return Column(
      children: [
        const SizedBox(height: 15),
        SizedBox(
          height: 230,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentBannerIndex = index);
            },
            itemCount: banners.length,
            itemBuilder:
                (context, index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(70),
                      topRight: Radius.circular(8),
                      bottomRight: Radius.circular(70),
                      bottomLeft: Radius.circular(8),
                    ),
                    image: DecorationImage(
                      image: CachedNetworkImageProvider(
                        banners[index].imageUrl,
                      ),
                      fit: BoxFit.fill,
                    ),

                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xB611699C),
                        blurRadius: 6,
                        offset: Offset(2, 4),
                      ),
                    ],
                  ),
                ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (i) => Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    _currentBannerIndex == i
                        ? const Color(0xFF11699C)
                        : Colors.grey,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  void filterSearch(String query, List<Category> categories) {
    setState(() {
      filteredCategories =
          categories.where((c) => c.name.contains(query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final medicinesAsync = ref.watch(medicinesProvider);
    final bannersAsync = ref.watch(bannersProvider);

    final isLoading =
        categoriesAsync.isLoading ||
        medicinesAsync.isLoading ||
        bannersAsync.isLoading;

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLogoAndTitle(),
              const SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xB611699C),
                      blurRadius: 3,
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
                child: SearchBarRedirect(
                  hintText: ' بحث عن دواء بديل',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SearchProductsScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              _buildServiceCards(),
              const SizedBox(height: 20),
              bannersAsync.when(
                data:
                    (banners) =>
                        banners.isNotEmpty
                            ? _buildBannerSlider(banners)
                            : const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (err, _) => Text("خطأ في تحميل البانرز: $err"),
              ),
              categoriesAsync.when(
                data: (categories) {
                  if (filteredCategories.isEmpty) {
                    filteredCategories = categories;
                  }
                  return _buildCategorySection(filteredCategories);
                },
                loading: () => const SizedBox.shrink(),
                error: (err, _) => Text("خطأ: $err"),
              ),
              medicinesAsync.when(
                data:
                    (products) => _buildProductRow(
                      title: 'وصل حديثًا',
                      products: products,
                      onSeeAllTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => AllProductsScreen(products: products),
                          ),
                        );
                      },
                    ),
                loading: () => const SizedBox.shrink(),
                error: (err, st) {
                  log(st.toString());
                  return Text(err.toString());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoAndTitle() {
    return Center(
      child: Column(
        children: [
          Image.asset(AppImages.pharmacyIcon, width: 100, height: 100),
          const SizedBox(height: 10),
          const Text(
            'الصيدلية',
            style: TextStyle(
              fontSize: 26,
              color: Color(0xFF11699C),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCards() {
    return Row(
      children: [
        _serviceCard("سهلناها عليك", Icons.card_giftcard, () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
          );
        }),
        _serviceCard("تواصل معنا", Icons.phone, () async {
          const phone = 'tel:+201234567890';
          if (await canLaunchUrl(Uri.parse(phone))) {
            await launchUrl(Uri.parse(phone));
          }
        }),
        _serviceCard("اطلب بالروشتة", Icons.receipt, () async {
          final picker = ImagePicker();
          final picked = await picker.pickImage(source: ImageSource.gallery);
          if (picked != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OcrScreen(image: File(picked.path)),
              ),
            );
          }
        }),
      ],
    );
  }

  Widget _serviceCard(String title, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Color(0xFF11699C), // لون الإطار
              width: 1, // سمك الإطار
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0xB63A3939),
                blurRadius: 3,
                offset: Offset(1, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF11699C),
                ),
                child: Icon(icon, color: Color(0xFFFFFFFF), size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xff000000),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(List<Category> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'الفئات',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF11699C),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = categories[index];
              return SizedBox(
                width: 100,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => ProductsByCategory(
                              categoryName: category.name,
                              categoryId: category.id,
                            ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 43,
                        backgroundColor: Color(0xFF11699C),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundImage: CachedNetworkImageProvider(
                            category.image,
                          ),
                        ),
                      ),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF11699C),
                          fontSize: 15,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductRow({
    required String title,
    required VoidCallback onSeeAllTap,
    required List<Product> products,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF11699C),
              ),
            ),
            TextButton(
              onPressed: onSeeAllTap,
              style: TextButton.styleFrom(
                foregroundColor:
                    Theme.of(
                      context,
                    ).colorScheme.primary, // لون النص الرئيسي (مودرن وديناميكي)
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600, // bolder قليلاً لمظهر حديث
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                minimumSize: const Size(0, 0), // ليأخذ مساحة النص فقط
                tapTargetSize:
                    MaterialTapTargetSize.shrinkWrap, // يقلل المساحة المحيطة
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    8,
                  ), // حواف مدورة خفيفة لمظهر مودرن
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "عرض الكل",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE07C23),
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Color(0xFFE07C23),
                  ), // سهم صغير للإشارة إلى "المزيد"
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCardWidget(product: product);
            },
          ),
        ),
      ],
    );
  }
}
