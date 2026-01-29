import 'package:flutter/material.dart';

class GestationalDiabetesPage extends StatelessWidget {
  final List<String> symptoms = [
    'زيادة العطش والجوع',
    'التبول المتكرر (خاصة ليلاً)',
    'الإرهاق والضعف العام',
    'الرؤية المشوشة',
    'العدوى المتكررة (مثل المهبلية أو الجلدية)',
    'فقدان وزن غير مبرر أو زيادة سريعة',
    'غالباً بدون أعراض واضحة - الفحص ضروري في الأسبوع 24-28',
  ];

  final List<Map<String, String>> glucoseTable = [
    {'الحالة': 'صائم (في الصباح)', 'المستوى الطبيعي': '<95 مجم/دي إل'},
    {'الحالة': 'ساعة بعد الوجبة', 'المستوى الطبيعي': '<140 مجم/دي إل'},
    {'الحالة': 'ساعتين بعد الوجبة', 'المستوى الطبيعي': '<120 مجم/دي إل'},
    {'الحالة': 'HbA1c (متوسط 3 أشهر)', 'المستوى الطبيعي': '<6% (يفضل <5.7%)'},
    {
      'الحالة': 'نقص سكر (تحذير)',
      'المستوى الطبيعي': '<70 مجم/دي إل - اتصل بالطبيب',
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
        title: Text('سكر الحمل: الأعراض والمستويات'),
        backgroundColor: Colors.orange.shade900,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange.shade50, Colors.white],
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
                'أعراض سكر الحمل الشائعة',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade900,
                ),
              ),
              SizedBox(height: 10),
              ...symptoms.map(
                (s) => Card(
                  color: Colors.white,
                  elevation: 9,
                  margin: EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      Icons.warning_amber,
                      color: Colors.orange.shade900,
                    ),
                    title: Text(s),
                  ),
                ),
              ),
              SizedBox(height: 30),
              Text(
                'جدول المستويات الطبيعية للسكر لدى الحامل',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade900,
                ),
              ),
              SizedBox(height: 10),
              DataTable(
                columns: [
                  DataColumn(
                    label: Text(
                      'الحالة',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'المستوى الطبيعي',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows:
                    glucoseTable
                        .map(
                          (row) => DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  row['الحالة']!,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              DataCell(
                                Text(
                                  row['المستوى الطبيعي']!,
                                  style: TextStyle(
                                    color: Colors.green.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
              ),
              SizedBox(height: 20),
              Text(
                'نصيحة: راقبي السكر بانتظام واستشيري الطبيب إذا ظهرت أعراض. الرعاية المبكرة مهمة للأم والجنين.',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
