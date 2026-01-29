import 'package:flutter/material.dart';

class FirstAidGuidePage extends StatefulWidget {
  const FirstAidGuidePage({Key? key}) : super(key: key);

  @override
  State<FirstAidGuidePage> createState() => _FirstAidGuidePageState();
}

class _FirstAidGuidePageState extends State<FirstAidGuidePage> {
  final Map<String, Map<String, dynamic>> firstAidData = {
    'لدغات الحشرات': {
      'steps':
          '1. اغسل المنطقة بصابون وماء.\n2. ضع كيس ثلج لتقليل التورم.\n3. ارفع الجزء المصاب.\nإذا حدث حساسية شديدة (صعوبة تنفس)، اتصل بالإسعاف فورًا.',
      'icon': Icons.bug_report,
      'color': Colors.green,
    },
    'لدغات الحيوانات': {
      'steps':
          '1. اضغط مباشرة على النزيف لإيقافه.\n2. اغسل الجرح جيدًا.\n3. غطِ الجرح بنظيف.\nاذهب للطبيب فورًا لفحص داء الكلب أو العدوى.',
      'icon': Icons.pets,
      'color': Colors.red,
    },
    'الحروق': {
      'steps':
          '1. برد المنطقة بماء بارد لـ10-20 دقيقة (لا ثلج مباشرة).\n2. غطِ بضمادة نظيفة فضفاضة.\n3. لا تستخدم زبدة أو زيوت.\nإذا كبيرة أو عميقة، اتصل بالإسعاف.',
      'icon': Icons.local_fire_department,
      'color': Colors.orange,
    },
    'الاختناق': {
      'steps':
          '1. شجع على السعال إذا خفيف.\n2. للبالغين: طبق مناورة هيمليك.\n3. للأطفال: صفعات على الظهر + ضغطات صدر.\nإذا فشل، اتصل بالإسعاف فورًا.',
      'icon': Icons.pan_tool,
      'color': Colors.deepPurple,
    },
    'النزيف الشديد': {
      'steps':
          '1. اضغط مباشرة باليد أو قماش نظيف لـ5-10 دقائق.\n2. ارفع الجزء فوق مستوى القلب.\n3. إذا استمر النزيف، استخدم عاصبة (tourniquet) إذا تم تدريبك.\nاتصل بالإسعاف.',
      'icon': Icons.bloodtype,
      'color': Colors.red.shade700,
    },
    'الإغماء': {
      'steps':
          '1. اجعل الشخص يستلقي وارفع ساقيه 30 سم.\n2. فك الملابس الضيقة.\n3. تحقق من التنفس؛ إذا توقف → ابدأ الإنعاش القلبي الرئوي.\nراقب حتى يستعيد الوعي.',
      'icon': Icons.airline_seat_flat,
      'color': Colors.blue,
    },
    'الكسور': {
      'steps':
          '1. لا تحرك الجزء المصاب.\n2. ثبته بجبيرة مؤقتة (عود + قماش).\n3. ضع ثلج ملفوف.\nاتصل بالإسعاف ولا تعطِ أكل أو شرب.',
      'icon': Icons.healing,
      'color': Colors.teal,
    },
    'التسمم': {
      'steps':
          '1. اتصل فورًا بمركز السموم: ١٢٢ (مصر) أو الطوارئ.\n2. لا تُسبب قيء إلا بتعليمات.\n3. احتفظ بعبوة السم أو عينة القيء.\nراقب التنفس والوعي.',
      'icon': Icons.warning_amber,
      'color': Colors.purple,
    },
  };

  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final filteredData =
        firstAidData.entries
            .where(
              (entry) => entry.key.contains(searchQuery) || searchQuery.isEmpty,
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_circle_right, color: Colors.white, size: 30),
        ),
        title: Text(
          'الإسعافات الأولية',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,

        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF5A5F), Color(0xFFFF8C61)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFFFF8C61).withOpacity(0.1), Colors.white],
          ),
        ),
        child: Column(
          children: [
            // شريط البحث
            // Padding(
            //   padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            //   child: TextField(
            //     onChanged: (value) {
            //       setState(() => searchQuery = value);
            //     },
            //     decoration: InputDecoration(
            //       hintText: 'ابحث عن حالة طارئة...',
            //       prefixIcon: const Icon(Icons.search),
            //       filled: true,
            //       fillColor: Colors.white,
            //       border: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(16),
            //         borderSide: BorderSide.none,
            //       ),
            //       focusedBorder: OutlineInputBorder(
            //         borderRadius: BorderRadius.circular(16),
            //         borderSide: const BorderSide(
            //           color: Color(0xFFFF5A5F),
            //           width: 2,
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            SizedBox(height: 40),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: filteredData.length,
                itemBuilder: (context, index) {
                  final entry = filteredData[index];
                  final String title = entry.key;
                  final data = entry.value;

                  return Card(
                    color: Colors.white,
                    elevation: 9,
                    margin: const EdgeInsets.only(bottom: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: (data['color'] as Color).withOpacity(
                          0.2,
                        ),
                        child: Icon(data['icon'], color: data['color']),
                      ),
                      title: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['steps'],
                          style: const TextStyle(
                            fontSize: 15.5,
                            height: 1.6,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton.icon(
                            onPressed: () {
                              // يمكنك إضافة اتصال هاتفي هنا
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('جاري الاتصال بالإسعاف...'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.phone, size: 20),
                            label: const Text('اتصل بالإسعاف 123'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red.shade900,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
