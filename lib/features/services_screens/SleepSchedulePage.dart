import 'package:flutter/material.dart';

class SleepSchedulePage extends StatelessWidget {
  final List<Map<String, String>> sleepRanges = [
    {'عمر': 'حديثي الولادة (0-3 أشهر)', 'ساعات': '14-17 ساعة'},
    {'عمر': 'رضع (4-11 شهر)', 'ساعات': '12-15 ساعة'},
    {'عمر': 'أطفال صغار (1-2 سنة)', 'ساعات': '11-14 ساعة'},
    {'عمر': 'ما قبل المدرسة (3-5 سنوات)', 'ساعات': '10-13 ساعة'},
    {'عمر': 'مدرسة (6-13 سنة)', 'ساعات': '9-11 ساعة'},
    {'عمر': 'مراهقين (14-17 سنة)', 'ساعات': '8-10 ساعات'},
    {'عمر': 'شباب (18-25 سنة)', 'ساعات': '7-9 ساعات'},
    {'عمر': 'بالغين (26-64 سنة)', 'ساعات': '7-9 ساعات'},
    {'عمر': 'كبار (65+ سنة)', 'ساعات': '7-8 ساعات'},
  ];

  final List<String> insomniaTips = [
    'حافظ على جدول نوم منتظم يوميًا، حتى في العطلات.',
    'تجنب الشاشات (هواتف، تلفزيون) ساعة قبل النوم.',
    'مارس الرياضة بانتظام، لكن ليس قبل النوم مباشرة.',
    'تجنب الكافيين والوجبات الثقيلة مساءً.',
    'اجعل غرفة النوم باردة، مظلمة، وهادئة.',
    'جرب تمارين التنفس أو التأمل للاسترخاء.',
    'إذا استمر الأرق، استشر طبيبًا لاستبعاد المشاكل الصحية.',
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
        title: Text('جدول النوم المثالي'),
        backgroundColor: Colors.indigo.shade900,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade100, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الساعات الموصى بها حسب العمر',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
              SizedBox(height: 10),
              ...sleepRanges.map(
                (range) => Card(
                  margin: EdgeInsets.only(bottom: 8),
                  color: Colors.white,
                  child: ListTile(
                    leading: Icon(Icons.bedtime, color: Colors.indigo.shade900),
                    title: Text(range['عمر']!),
                    trailing: Text(
                      range['ساعات']!,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
              Text(
                'نصائح لعلاج الأرق',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
              ),
              SizedBox(height: 10),
              ...insomniaTips.map(
                (tip) => ListTile(
                  leading: Icon(
                    Icons.lightbulb_outline,
                    color: Colors.yellow.shade700,
                  ),
                  title: Text(tip),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
