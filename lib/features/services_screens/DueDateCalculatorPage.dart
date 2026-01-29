import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DueDateCalculatorPage extends StatefulWidget {
  @override
  _DueDateCalculatorPageState createState() => _DueDateCalculatorPageState();
}

class _DueDateCalculatorPageState extends State<DueDateCalculatorPage> {
  DateTime? lastPeriodDate;
  DateTime? dueDate;
  int currentWeek = 0;
  String stage = '';

  void calculateDueDate() {
    if (lastPeriodDate == null) return;
    setState(() {
      dueDate = lastPeriodDate!.add(Duration(days: 280)); // 40 أسبوع
      final now = DateTime.now();
      final diff = now.difference(lastPeriodDate!).inDays;
      currentWeek = (diff / 7).floor() + 1;
      if (currentWeek < 1) currentWeek = 1;
      if (currentWeek > 40) currentWeek = 40;

      if (currentWeek <= 12)
        stage = "الثلث الأول";
      else if (currentWeek <= 27)
        stage = "الثلث الثاني";
      else
        stage = "الثلث الثالث";
    });
  }

  final List<Map<String, String>> weeksSummary = [
    {
      "week": "1-4",
      "title": "تكوّن الجنين",
      "desc": "الحجم: حبة السمسم ← القلب يبدأ بالنبض",
    },
    {
      "week": "5-8",
      "title": "الأعضاء تتشكل",
      "desc": "الأطراف، الأذن، العينين.. كلها بدأت",
    },
    {
      "week": "9-12",
      "title": "نهاية الثلث الأول",
      "desc": "الجنين الآن 6-7 سم، يتحرك!",
    },
    {
      "week": "13-16",
      "title": "يظهر الجنس",
      "desc": "تبدأ الأعضاء التناسلية بالظهور",
    },
    {
      "week": "17-20",
      "title": "تشعرين بالحركة",
      "desc": "الرفرفة الأولى (الأسبوع 18-20)",
    },
    {"week": "21-24", "title": "الرئتين تتطوران", "desc": "يبدأ يسمع صوتك"},
    {
      "week": "25-28",
      "title": "الثلث الثاني انتهى",
      "desc": "وزنه حوالي 1 كجم",
    },
    {
      "week": "29-32",
      "title": "يزيد الوزن بسرعة",
      "desc": "الدهون تتراكم تحت الجلد",
    },
    {
      "week": "33-36",
      "title": "الاستعداد للولادة",
      "desc": "ينزل للحوض غالبًا",
    },
    {"week": "37-40", "title": "تمام الحمل", "desc": "جاهز للقاء العالم!"},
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
        title: Text("حاسبة موعد الولادة"),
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
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                color: Colors.white,
                elevation: 10,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        "آخر دورة شهرية؟",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink.shade900,
                        ),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: Icon(Icons.calendar_today, color: Colors.white),
                        label: Text(
                          lastPeriodDate == null
                              ? "اختر التاريخ"
                              : DateFormat(
                                'yyyy/MM/dd',
                              ).format(lastPeriodDate!),
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink.shade900,
                          padding: EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 30,
                          ),
                          shape: StadiumBorder(),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().subtract(
                              Duration(days: 30),
                            ),
                            firstDate: DateTime.now().subtract(
                              Duration(days: 300),
                            ),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() => lastPeriodDate = picked);
                            calculateDueDate();
                          }
                        },
                      ),
                      if (dueDate != null) ...[
                        SizedBox(height: 30),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.pink.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "الموعد المتوقع للولادة",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                DateFormat(
                                  'yyyy/MM/dd   EEEE',
                                ).format(dueDate!),
                                style: TextStyle(
                                  fontSize: 24,
                                  color: Colors.pink.shade800,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                "أنتِ الآن في الأسبوع $currentWeek - $stage",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "مراحل الحمل باختصار",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.pink.shade900,
                ),
              ),
              SizedBox(height: 10),
              ...weeksSummary
                  .map(
                    (w) => Card(
                      color: Colors.white,
                      elevation: 10,
                      margin: EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.pink.shade100,
                          child: Text(
                            w["week"]!,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.pink.shade900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        title: Text(
                          w["title"]!,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(w["desc"]!),
                      ),
                    ),
                  )
                  .toList(),
            ],
          ),
        ),
      ),
    );
  }
}
