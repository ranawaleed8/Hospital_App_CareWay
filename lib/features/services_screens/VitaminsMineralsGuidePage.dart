import 'package:flutter/material.dart';

class VitaminsMineralsGuidePage extends StatelessWidget {
  final List<Map<String, String>> nutrients = [
    {
      'اسم': 'فيتامين A',
      'نقص': 'مشاكل في الرؤية، ضعف المناعة، جفاف الجلد',
      'مصادر': 'جزر، بطاطا حلوة، سبانخ، كبد',
    },
    {
      'اسم': 'فيتامين B1 (ثيامين)',
      'نقص': 'تعب، ضعف عضلي، مشاكل عصبية',
      'مصادر': 'حبوب كاملة، لحم خنزير، بذور',
    },
    {
      'اسم': 'فيتامين B12',
      'نقص': 'أنيميا، خدر في الأطراف، تعب شديد',
      'مصادر': 'لحوم، أسماك، بيض، منتجات ألبان',
    },
    {
      'اسم': 'فيتامين C',
      'نقص': 'نزيف اللثة، ضعف المناعة، إرهاق',
      'مصادر': 'برتقال، فراولة، فلفل أحمر، كيوي',
    },
    {
      'اسم': 'فيتامين D',
      'نقص': 'ألم عظام، ضعف عضلات، اكتئاب',
      'مصادر': 'أشعة شمس، سمك دهني (سالمون)، صفار بيض',
    },
    {
      'اسم': 'فيتامين E',
      'نقص': 'ضعف عضلي، مشاكل عصبية',
      'مصادر': 'لوز، بذور عباد الشمس، زيوت نباتية',
    },
    {
      'اسم': 'فيتامين K',
      'نقص': 'نزيف سهل، كدمات',
      'مصادر': 'خضروات خضراء (سبانخ، كرنب)',
    },
    {
      'اسم': 'كالسيوم',
      'نقص': 'هشاشة عظام، تشنجات عضلية',
      'مصادر': 'حليب، زبادي، جبن، خضروات خضراء',
    },
    {
      'اسم': 'حديد',
      'نقص': 'أنيميا، تعب، شحوب',
      'مصادر': 'لحوم حمراء، فول، سبانخ، عدس',
    },
    {
      'اسم': 'مغنيسيوم',
      'نقص': 'تشنجات عضلية، إرهاق، عدم انتظام قلب',
      'مصادر': 'لوز، سبانخ، أفوكادو، شوكولاتة داكنة',
    },
    {
      'اسم': 'بوتاسيوم',
      'نقص': 'ضعف عضلي، تقلصات، عدم انتظام قلب',
      'مصادر': 'موز، بطاطس، برتقال، فاصوليا',
    },
    {
      'اسم': 'زنك',
      'نقص': 'ضعف مناعة، تساقط شعر، إسهال',
      'مصادر': 'لحوم، محار، بذور، جوز',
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
        title: Text('دليل الفيتامينات والمعادن'),
        backgroundColor: Color(0x89028102),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5FCF1), Colors.white],

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: nutrients.length,
          itemBuilder: (context, index) {
            var nutrient = nutrients[index];
            return Card(
              color: Colors.white,
              margin: EdgeInsets.only(bottom: 12),
              elevation: 9,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExpansionTile(
                leading: Icon(
                  Icons.local_florist,
                  color: Colors.green.shade900,
                ),
                title: Text(
                  nutrient['اسم']!,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أعراض النقص: ${nutrient['نقص']}',
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'مصادر غذائية غنية: ${nutrient['مصادر']}',
                          style: TextStyle(color: Colors.green.shade900),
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
