import 'package:flutter/material.dart';

class MedicineDosagePage extends StatefulWidget {
  const MedicineDosagePage({super.key});
  @override
  State<MedicineDosagePage> createState() => _MedicineDosagePageState();
}

class _MedicineDosagePageState extends State<MedicineDosagePage> {
  double weight = 20.0;

  final List<Map<String, dynamic>> sections = [
    {
      "title": "خافض حرارة ومسكن ألم",
      "icon": Icons.thermostat,
      "items": [
        {
          "type": "الخافض الأول الشائع (شراب أو لبوس)",
          "dose": "15 مجم لكل كجم كل 6 ساعات",
          "max": "أقصى 4 مرات في اليوم\nأقصى 75 مجم/كجم/يوم",
          "note": "آمن من أول يوم في العمر",
          "calc": 15.0,
        },
        {
          "type": "الخافض الثاني المضاد للالتهاب",
          "dose": "10 مجم لكل كجم كل 6-8 ساعات",
          "max": "أقصى 40 مجم/كجم/يوم\nممنوع تحت 6 شهور إلا بوصفة",
          "note": "ممنوع مع الجفاف أو مشاكل الكلى",
          "calc": 10.0,
        },
      ],
    },
    {
      "title": "كحة وسيلان أنف وحساسية",
      "icon": Icons.air,
      "items": [
        {
          "type": "شراب مضاد للحساسية (ينيم)",
          "dose":
              "تحت سنتين: بوصفة فقط\n2-5 سنوات: 1 مجم كل 6-8 س\n6-12 سنة: 2 مجم",
          "max": "يسبب نعاس قوي",
          "note": "لا يُستخدم مع كحة فيها بلغم كثير",
          "calc": 0.0,
        },
      ],
    },
    {
      "title": "فيتامينات ومكملات",
      "icon": Icons.medication_liquid,
      "items": [
        {
          "type": "قطرات فيتامين د",
          "dose":
              "الرضع: 400 وحدة يوميًا\nالأطفال الأكبر: 600-1000 وحدة يوميًا",
          "max": "لا يزيد عن 4000 وحدة يوميًا",
          "note": "ضروري لكل رضيع يرضع طبيعي فقط",
          "calc": 0.0,
        },
      ],
    },
    {
      "title": "إسهال وقيء",
      "icon": Icons.healing,
      "items": [
        {
          "type": "علاج الزنك",
          "dose":
              "تحت 6 أشهر: 10 مجم يوميًا\nفوق 6 أشهر: 20 مجم يوميًا\nلمدة 10-14 يوم",
          "max": "للإسهال الحاد فقط",
          "note": "يقلل مدة الإسهال بمعدل كبير جدًا",
          "calc": 0.0,
        },
      ],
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
        title: Text("جرعات الأطفال"),
        backgroundColor: Color(0xFF134188),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0x27134188), Colors.white],

            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // وزن الطفل
            Card(
              margin: const EdgeInsets.all(16),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      "وزن الطفل (كجم)",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Slider(
                      value: weight,
                      min: 2.5,
                      max: 80,
                      divisions: 775,
                      label: weight.toStringAsFixed(1),
                      activeColor: Color(0xFF134188),
                      onChanged: (v) => setState(() => weight = v),
                    ),
                    Text(
                      "${weight.toStringAsFixed(1)} كجم",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF134188),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // الأقسام
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: sections.length,
                itemBuilder: (ctx, i) {
                  final sec = sections[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    color: Colors.white,
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ExpansionTile(
                      leading: Icon(sec["icon"], color: Color(0xFF134188)),
                      title: Text(
                        sec["title"],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: Colors.white,
                      children:
                          sec["items"].map<Widget>((item) {
                            final double calc = item["calc"];
                            final bool showCalc = calc > 0;
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item["type"],
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (showCalc)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Color(0x4F134188),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        "الجرعة الآن: ${(calc * weight).round()} مجم",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF134188),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "الجرعة العامة: ${item["dose"]}",
                                    style: const TextStyle(height: 1.5),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "الحد الأقصى: ${item["max"]}",
                                    style: TextStyle(
                                      color: Colors.red.shade700,
                                      fontWeight: FontWeight.bold,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "ملاحظات: ${item["note"]}",
                                    style: const TextStyle(
                                      fontStyle: FontStyle.italic,
                                      height: 1.5,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            );
                          }).toList(),
                    ),
                  );
                },
              ),
            ),

            // التحذير الكبير في الأسفل
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade900),
              ),
              child: const Text(
                "تحذير هام جدًا:\nهذه جرعات استرشادية عامة فقط، لا تُغني أبدًا عن استشارة الطبيب أو الصيدلي.\nراجع الطبيب دائمًا قبل إعطاء أي دواء للطفل.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB71C1C),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
