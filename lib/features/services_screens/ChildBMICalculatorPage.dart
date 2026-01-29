import 'package:flutter/material.dart';

class ChildBMICalculatorPage extends StatefulWidget {
  @override
  _ChildBMICalculatorPageState createState() => _ChildBMICalculatorPageState();
}

class _ChildBMICalculatorPageState extends State<ChildBMICalculatorPage> {
  double height = 120; // سم
  double weight = 25; // كجم
  int ageYears = 5;
  int ageMonths = 0;
  String gender = 'ذكر';

  String result = '';
  Color resultColor = Colors.green;

  void calculateChildBMI() {
    double bmi = weight / ((height / 100) * (height / 100));
    int totalMonths = ageYears * 12 + ageMonths;

    // تصنيف حسب منحنيات WHO (مبسط جدًا للعرض)
    String status;
    if (totalMonths < 60) {
      // أقل من 5 سنوات
      if (bmi < 13)
        status = 'نحافة شديدة';
      else if (bmi < 14)
        status = 'نحافة';
      else if (bmi < 18.5)
        status = 'وزن طبيعي';
      else if (bmi < 20)
        status = 'زيادة وزن';
      else
        status = 'سمنة';
    } else {
      // 5–18 سنة
      if (bmi < 14)
        status = 'نحافة شديدة';
      else if (bmi < 15.5)
        status = 'نحافة';
      else if (bmi < 23)
        status = 'وزن طبيعي';
      else if (bmi < 28)
        status = 'زيادة وزن';
      else
        status = 'سمنة';
    }

    setState(() {
      result = 'BMI = ${bmi.toStringAsFixed(1)}\n$status';
      if (status.contains('نحافة'))
        resultColor = Colors.orange.shade900;
      else if (status.contains('طبيعي'))
        resultColor = Colors.green.shade900;
      else
        resultColor = Colors.red.shade900;
    });
  }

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
        title: Text('حاسبة BMI للأطفال'),
        backgroundColor: Colors.purple.shade900,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Card(
            elevation: 10,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'بيانات الطفل',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple.shade900,
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text('العمر: $ageYears سنة و $ageMonths أشهر'),
                      ),
                      Expanded(
                        child: Slider(
                          value: ageYears.toDouble(),
                          min: 2,
                          max: 18,
                          divisions: 16,
                          label: ageYears.toString(),
                          onChanged:
                              (v) => setState(() => ageYears = v.round()),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text('الشهر الإضافي: $ageMonths'),
                      Expanded(
                        child: Slider(
                          value: ageMonths.toDouble(),
                          min: 0,
                          max: 11,
                          divisions: 11,
                          onChanged:
                              (v) => setState(() => ageMonths = v.round()),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: gender,
                    decoration: InputDecoration(
                      labelText: 'الجنس',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items:
                        ['ذكر', 'أنثى']
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                    onChanged: (v) => setState(() => gender = v!),
                  ),
                  SizedBox(height: 20),
                  Text('الطول (سم)', style: TextStyle(fontSize: 18)),
                  Slider(
                    value: height,
                    min: 70,
                    max: 200,
                    divisions: 130,
                    label: height.toInt().toString(),
                    activeColor: Colors.purple.shade900,
                    onChanged: (v) => setState(() => height = v),
                  ),
                  Text(
                    '${height.toInt()} سم',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  Text('الوزن (كجم)', style: TextStyle(fontSize: 18)),
                  Slider(
                    value: weight,
                    min: 10,
                    max: 120,
                    divisions: 110,
                    label: weight.toInt().toString(),
                    activeColor: Colors.purple.shade900,
                    onChanged: (v) => setState(() => weight = v),
                  ),
                  Text(
                    '${weight.toInt()} كجم',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: calculateChildBMI,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade900,
                      padding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 50,
                      ),
                      shape: StadiumBorder(),
                    ),
                    child: Text(
                      'احسب',
                      style: TextStyle(fontSize: 20, color: Colors.white),
                    ),
                  ),
                  if (result.isNotEmpty) ...[
                    SizedBox(height: 30),
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: resultColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: resultColor, width: 3),
                      ),
                      child: Text(
                        result,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: resultColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
