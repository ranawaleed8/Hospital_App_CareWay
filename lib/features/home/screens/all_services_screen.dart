import 'package:flutter/material.dart';
import 'home_screen.dart';

class AllServicesScreen extends StatelessWidget {
  final List<ServiceItem> allItems;

  const AllServicesScreen({super.key, required this.allItems});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // 👈 كده هنلغي زر الرجوع الافتراضي
        title: Text(
          "الخدمات",
          style: TextStyle(
            fontSize: 22,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF11699C),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.close_rounded, // 👈 أيقونة الإغلاق
              color: Colors.white,
              size: 28,
            ),
            onPressed: () {
              Navigator.pop(context); // 👈 يقفل الصفحة
            },
          ),
        ],
      ),

      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: allItems.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemBuilder: (context, index) {
          final item = allItems[index];
          return GestureDetector(
            onTap: () {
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
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 40,
                        ),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // زر الإغلاق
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
            },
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
                    color: const Color(0xFF0C4769).withOpacity(0.4),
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
    );
  }
}
