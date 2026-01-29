import 'package:flutter/material.dart';

class DrugInteractionsPage extends StatelessWidget {
  final List<Map<String, String>> interactions = [
    {'دواء 1': 'وارفارين', 'دواء 2': 'أسبرين أو بروفين', 'خطر': 'نزيف شديد'},
    {
      'دواء 1': 'كونجستال/سودافيد',
      'دواء 2': 'أدوية الاكتئاب (SSRI)',
      'خطر': 'متلازمة السيروتونين',
    },
    {
      'دواء 1': 'ستاتين (ليبيتور)',
      'دواء 2': 'عصير جريب فروت',
      'خطر': 'تسمم عضلي',
    },
    {
      'دواء 1': 'ديجوكسين',
      'دواء 2': 'فيرسيدارون (للقلب)',
      'خطر': 'سمية ديجوكسين',
    },
    {
      'دواء 1': 'أدوية السكر (ميتفورمين)',
      'دواء 2': 'كحول',
      'خطر': 'حماض لاكتيكي',
    },
    {'دواء 1': 'بانادول كتير', 'دواء 2': 'كحول', 'خطر': 'تلف الكبد'},
    {
      'دواء 1': 'مضادات حيوية (سيبروفلوكساسين)',
      'دواء 2': 'منتجات الألبان',
      'خطر': 'يمنع امتصاص المضاد',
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
        title: Text('تفاعلات الأدوية الخطيرة'),
        backgroundColor: Colors.red.shade900,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: interactions.length,
          itemBuilder: (context, i) {
            var item = interactions[i];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              color: Colors.red.shade50,
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: Icon(
                  Icons.warning,
                  color: Colors.red.shade900,
                  size: 40,
                ),
                title: Text(
                  '${item['دواء 1']} + ${item['دواء 2']}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'الخطر: ${item['خطر']}',
                  style: TextStyle(
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
