import 'package:flutter/material.dart';

class CommonSymptomsGuidePage extends StatelessWidget {
  final List<Map<String, dynamic>> diseases = [
    {
      'المرض': 'التهاب الزائدة الدودية',
      'أعراض خطيرة':
          'ألم شديد يبدأ حول السرة ثم ينتقل لأسفل اليمين، حرارة، قيء، لا تطيق لمس البطن',
      'متى نروح فورًا': 'خلال ساعات (لو اتأخرت ممكن تنفجر الزائدة وتسبب تسمم)',
      'درجة': 5, // أعلى خطورة
    },
    {
      'المرض': 'المغص الكلوي (حصوات الكلى)',
      'أعراض خطيرة':
          'ألم مفاجئ جدًا في الجنب أو أسفل الظهر ينتقل للفخد أو الخصيتين، دم في البول، قيء، تعرق بارد',
      'متى نروح فورًا': 'فورًا للطوارئ (خاصة لو مع حرارة أو قيء مستمر)',
      'درجة': 5,
    },
    {
      'المرض': 'التهاب الأذن الوسطى (خاصة عند الأطفال)',
      'أعراض خطيرة':
          'ألم شديد في الأذن، حرارة فوق 38.5، صديد أو سائل يخرج من الأذن، الطفل يبكي كتير ويمسك أذنه',
      'متى نروح فورًا':
          'لو الحرارة عالية أو استمر الألم أكتر من يومين أو خرج صديد',
      'درجة': 4,
    },
    {
      'المرض': 'التهاب المسالك البولية (UTI)',
      'أعراض خطيرة':
          'حرقان شديد في البول، بول متكرر بكميات قليلة، دم أو ريحة قوية، ألم أسفل البطن أو الظهر',
      'متى نروح فورًا': 'لو مع حرارة أو قشعريرة (يعني وصل الكلى) أو لو حامل',
      'درجة': 4,
    },
    {
      'المرض': 'التهاب المعدة والأمعاء الفيروسي (تسمم)',
      'أعراض خطيرة':
          'إسهال وقيء مستمر أكتر من 24 ساعة، جفاف (قلة بول، فم جاف، دوخة لما يقف)',
      'متى نروح فورًا':
          'لو الطفل أقل من 3 سنين، أو علامات جفاف، أو دم في البراز',
      'درجة': 3,
    },
    {
      'المرض': 'التهاب الحلق البكتيري (سترب)',
      'أعراض خطيرة':
          'حرارة عالية، لوزتين مليانة صديد، ألم شديد في البلع، بدون كحة أو سيلان أنف',
      'متى نروح فورًا': 'لو استمر أكتر من 48 ساعة أو ظهر طفح جلدي (قرمزية)',
      'درجة': 3,
    },
    {
      'المرض': 'الربو أو ضيق التنفس',
      'أعراض خطيرة':
          'صفير في الصدر، ضيق تنفس شديد، لا يقدر يتكلم جملة كاملة، شفايف زرقان',
      'متى نروح فورًا': 'فورًا 122 أو أقرب طوارئ',
      'درجة': 5,
    },
    {
      'المرض': 'التهاب السحايا (نادر لكن خطير)',
      'أعراض خطيرة':
          'حرارة عالية + صداع شديد + تيبس في الرقبة + قيء نفور + طفح جلدي أحمر لا يختفي بالضغط',
      'متى نروح فورًا': 'فورًا للطوارئ – ممكن يسبب وفاة خلال ساعات',
      'درجة': 5,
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
        title: const Text('متى نروح للدكتور فورًا؟'),
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.grey[100],
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: diseases.length,
          itemBuilder: (context, index) {
            var item = diseases[index];
            int severity = item['درجة'] as int;
            Color accentColor =
                severity >= 5
                    ? Colors.red[900]!
                    : severity >= 4
                    ? Colors.orange[900]!
                    : Colors.amber[900]!;

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 10,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {}, // يمكن إضافة توسيع لو حابة
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber,
                            color: accentColor,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item['المرض'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'الأعراض الخطيرة:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['أعراض خطيرة'],
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          item['متى نروح فورًا'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.grey[900],
        child: const Text(
          'تحذير: لو في شك.. ما تترددش وروح للطوارئ فورًا!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
