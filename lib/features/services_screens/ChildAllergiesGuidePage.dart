import 'package:flutter/material.dart';

class ChildAllergiesGuidePage extends StatelessWidget {
  final Map<String, Map<String, dynamic>> allergies = {
    'لبن البقر': {
      'أعراض': 'طفح جلدي، قيء، إسهال، صعوبة في التنفس',
      'إدارة':
          'تجنب المنتجات الألبانية، استخدم بدائل مثل حليب الصويا أو اللوز، استشر طبيب لإجراء اختبارات',
      'icon': Icons.local_drink,
      'color': Colors.blue.shade100,
    },
    'البيض': {
      'أعراض': 'حكة، تورم، سعال، إسهال',
      'إدارة':
          'تجنب البيض، يُنصح بإدخاله مبكرًا (4-6 أشهر) للوقاية، استخدم الإبينفرين في الحالات الشديدة',
      'icon': Icons.egg,
      'color': Colors.amber.shade100,
    },
    'فول سوداني': {
      'أعراض': 'حساسية شديدة، شرى، صدمة تأقية (أنافيلاكسي)',
      'إدارة': 'تجنب تمامًا، أدخله مبكرًا للوقاية، احمل قلم إبينفرين دائمًا',
      'icon': Icons.grain,
      'color': Colors.orange.shade100,
    },
    'جوز الشجر': {
      'أعراض': 'تورم، ضيق تنفس، طفح جلدي',
      'إدارة': 'تجنب جميع المكسرات، اختبار جلدي، علاج طارئ جاهز',
      'icon': Icons.nature,
      'color': Colors.brown.shade100,
    },
    'قمح/جلوتين': {
      'أعراض': 'إسهال، ألم بطن، طفح (في حالة السيلياك أو الحساسية)',
      'إدارة': 'اتباع نظام غذائي خالٍ من الجلوتين، استشارة أخصائي تغذية',
      'icon': Icons.breakfast_dining,
      'color': Colors.amber.shade200,
    },
    'صويا': {
      'أعراض': 'قيء، إسهال، طفح جلدي',
      'إدارة':
          'تجنب منتجات الصويا، غالبًا ما تختفي الحساسية مع التقدم في العمر',
      'icon': Icons.eco,
      'color': Colors.green.shade100,
    },
    'سمك/محار': {
      'أعراض': 'تورم، صعوبة تنفس، صدمة تأقية',
      'إدارة': 'تجنب الأسماك والمحار، اختبار حساسية، إبينفرين للحالات الشديدة',
      'icon': Icons.set_meal,
      'color': Colors.cyan.shade100,
    },
    'سمسم': {
      'أعراض': 'حكة، تورم، سعال',
      'إدارة':
          'تجنب الطحينة والمنتجات المحتوية على السمسم، يُنصح بإدخاله مبكرًا للوقاية',
      'icon': Icons.bakery_dining,
      'color': Colors.deepOrange.shade100,
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_circle_right,
            color: Color(0xFFFFFFFF),
            size: 32,
          ),
        ),
        title: Text(
          'دليل حساسية الأطفال الشائعة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFD59C9C), // برتقالي فاتح جدًا مهدئ
              Color(0xFFFFF9F5),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: allergies.length,
            itemBuilder: (context, index) {
              String key = allergies.keys.elementAt(index);
              var item = allergies[key]!;

              return Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Material(
                  elevation: 10,
                  borderRadius: BorderRadius.circular(20),
                  shadowColor: Colors.black12,
                  child: Card(
                    elevation: 10,
                    color: Colors.white,
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      childrenPadding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        child: Icon(
                          item['icon'],
                          color: Color(0xFF6894DA),
                          size: 28,
                        ),
                      ),
                      title: Text(
                        key,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 19,
                          color: Color(0xFF45608D),
                        ),
                      ),
                      children: [
                        Divider(thickness: 1, color: Color(0xFF6894DA)),
                        _buildInfoRow(
                          'الأعراض',
                          item['أعراض'],
                          Icons.warning_amber,
                          Colors.red.shade200,
                        ),
                        SizedBox(height: 12),
                        _buildInfoRow(
                          'الإدارة والعلاج',
                          item['إدارة'],
                          Icons.medical_services,
                          Colors.indigo.shade300,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String text, IconData icon, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 26),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF45608D),
                ),
              ),
              SizedBox(height: 4),
              Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
