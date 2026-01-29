import 'package:flutter/material.dart';

class PregnancyFoodGuidePage extends StatelessWidget {
  final List<Map<String, dynamic>> monthsGuide = [
    {
      'شهر': '1-3',
      'مسموح': 'فواكه، خضار، بروتين، حبوب كاملة، مكسرات',
      'ممنوع': 'سمك نيء، جبن طري، كبد، كافيين >200 مجم',
      'نصيحة': 'حمض الفوليك 400 ميكرو يوميًا',
    },
    {
      'شهر': '4-6',
      'مسموح': 'سمك مطبوخ (سالمون، تونة قليلة الزئبق)، بيض مطبوخ جيدًا',
      'ممنوع': 'لحوم نيئة، كافيين كتير، أناناس بكميات كبيرة',
      'نصيحة': 'كالسيوم 1000 مجم + حديد يوميًا',
    },
    {
      'شهر': '7-9',
      'مسموح': 'تمر (7 تمرات يوميًا = طاقة وحديد)',
      'ممنوع': 'أعشاب غير معروفة، أسماك عالية الزئبق (قرش، مارلين)',
      'نصيحة': 'بروتين عالي، ماء كتير، مشي يومي',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_circle_right, color: Colors.white, size: 30),
        ),
        title: Text('دليل أكل الحامل'),
        backgroundColor: Colors.pink.shade900,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.pink.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: monthsGuide.length,
          itemBuilder: (context, i) {
            var m = monthsGuide[i];
            return Card(
              margin: EdgeInsets.only(bottom: 16),
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.pink.shade100,
                  child: Icon(
                    Icons.lightbulb_outline,
                    color: Colors.pink.shade900,
                  ),
                ),
                title: Text(
                  'الشهر ${m['شهر']}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.black,
                  ),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green.shade200,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'مسموح: ${m['مسموح']}',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.cancel, color: Colors.red.shade200),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'ممنوع: ${m['ممنوع']}',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb,
                              color: Colors.orange.shade200,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                m['نصيحة'],
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
