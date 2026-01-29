import 'package:flutter/material.dart';

class VaccinationSchedulePage extends StatelessWidget {
  final List<Map<String, String>> childSchedule = [
    {
      'العمر': 'عند الولادة',
      'التطعيمات': 'BCG (السل), OPV0 (شلل 0), HepB1 (التهاب الكبد B)',
    },
    {
      'العمر': '2 أشهر',
      'التطعيمات':
          'Pentavalent1 (دفتيريا، كزاز، السعال، هيب B، هيب A), PCV1 (الالتهاب الرئوي), OPV1, Rotavirus1',
    },
    {'العمر': '4 أشهر', 'التطعيمات': 'Pentavalent2, PCV2, OPV2, Rotavirus2'},
    {
      'العمر': '6 أشهر',
      'التطعيمات': 'Pentavalent3, PCV3, OPV3, Rotavirus3, IPV1 (شلل الحقن)',
    },
    {'العمر': '9 أشهر', 'التطعيمات': 'Measles1 (الحصبة)'},
    {'العمر': '12 شهر', 'التطعيمات': 'MMR (حصبة ألمانية، خناق)'},
    {
      'العمر': '18 شهر',
      'التطعيمات':
          'DTP booster (دفتيريا، كزاز، سعال), OPV booster, PCV booster',
    },
  ];

  final List<Map<String, String>> adultSchedule = [
    {'العمر': 'كل 10 سنوات', 'التطعيمات': 'Td (دفتيريا، كزاز)'},
    {'العمر': 'للحوامل', 'التطعيمات': 'Td1 و Td2 (إذا لم يكن محدث)'},
    {
      'العمر': 'فوق 50 سنة',
      'التطعيمات': 'Influenza سنويًا، Pneumococcal إذا عالي الخطر',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_circle_right, color: Colors.white, size: 30),
          ),
          title: Text('جدول التطعيمات في مصر'),
          backgroundColor: Colors.green.shade900,
          foregroundColor: Colors.white,
          bottom: TabBar(
            labelColor: Colors.white, // النص المحدد أبيض
            unselectedLabelColor:
                Colors.white60, // النص غير المحدد أبيض شفاف شوية عشان التمييز
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 15,
            ),
            indicatorColor: Colors.white, // لون الخط السفلي
            indicatorWeight: 3, // سمك الخط السفلي
            indicatorSize: TabBarIndicatorSize.tab, // يغطي عرض الـ tab كامل
            indicator: UnderlineTabIndicator(
              // شكل مودرن مدور قليلاً
              borderRadius: BorderRadius.circular(3),
              borderSide: const BorderSide(color: Colors.white, width: 4),
              insets: const EdgeInsets.symmetric(horizontal: 16),
            ),
            labelPadding: const EdgeInsets.symmetric(
              horizontal: 24,
            ), // مسافات أجمل
            tabs: const [Tab(text: 'الأطفال'), Tab(text: 'الكبار')],
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade50, Colors.white],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: TabBarView(
            children: [
              ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: childSchedule.length,
                itemBuilder: (context, index) {
                  var item = childSchedule[index];
                  return Card(
                    color: Colors.white,
                    margin: EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          (index + 1).toString(),
                          style: TextStyle(color: Colors.green.shade900),
                        ),
                        backgroundColor: Colors.green.shade100,
                      ),
                      title: Text(
                        item['العمر']!,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(item['التطعيمات']!),
                    ),
                  );
                },
              ),
              ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: adultSchedule.length,
                itemBuilder: (context, index) {
                  var item = adultSchedule[index];
                  return Card(
                    color: Colors.white,
                    margin: EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(
                        Icons.no_adult_content,
                        color: Colors.green.shade900,
                      ),
                      title: Text(
                        item['العمر']!,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(item['التطعيمات']!),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
