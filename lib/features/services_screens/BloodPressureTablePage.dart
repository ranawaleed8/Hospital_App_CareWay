import 'package:flutter/material.dart';

class BloodPressureTablePage extends StatefulWidget {
  @override
  _BloodPressureTablePageState createState() => _BloodPressureTablePageState();
}

class _BloodPressureTablePageState extends State<BloodPressureTablePage> {
  double systolic = 120;
  double diastolic = 80;
  String classification = '';
  Color classColor = Colors.green;

  void classifyBP() {
    setState(() {
      if (systolic < 90 || diastolic < 60) {
        classification = 'منخفض (Hypotension)';
        classColor = Colors.blue.shade900;
      } else if (systolic < 120 && diastolic < 80) {
        classification = 'طبيعي (Normal)';
        classColor = Colors.green.shade900;
      } else if (systolic >= 120 && systolic < 130 && diastolic < 80) {
        classification = 'مرتفع قليلاً (Elevated)';
        classColor = Colors.yellow.shade900;
      } else if ((systolic >= 130 && systolic < 140) ||
          (diastolic >= 80 && diastolic < 90)) {
        classification = 'مرتفع مرحلة 1 (Stage 1 Hypertension)';
        classColor = Colors.orange.shade900;
      } else {
        classification = 'مرتفع مرحلة 2 (Stage 2 Hypertension)';
        classColor = Colors.red.shade900;
      }
    });
  }

  final List<Map<String, dynamic>> bpRanges = [
    {'عمر': 'حديثي الولادة (0-1 شهر)', 'أنثى/ذكر': '45-80 / 30-55'},
    {'عمر': 'رضع (1-12 شهر)', 'أنثى/ذكر': '70-100 / 40-70'},
    {'عمر': 'أطفال (1-5 سنوات)', 'أنثى/ذكر': '80-110 / 50-80'},
    {'عمر': 'أطفال (6-13 سنة)', 'أنثى/ذكر': '85-120 / 55-80'},
    {'عمر': 'مراهقين (14-18 سنة)', 'أنثى/ذكر': '90-120 / 60-80'},
    {'عمر': 'شباب (18-39 سنة)', 'أنثى': '110/68', 'ذكر': '119/70'},
    {'عمر': 'منتصف العمر (40-59 سنة)', 'أنثى': '122/74', 'ذكر': '124/77'},
    {'عمر': 'كبار (60+ سنة)', 'أنثى': '139/68', 'ذكر': '133/69'},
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
        title: Text('جدول ضغط الدم'),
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
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'جدول الضغط الطبيعي حسب العمر والجنس',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade900,
                ),
              ),
              SizedBox(height: 10),
              DataTable(
                columns: [
                  DataColumn(
                    label: Text(
                      'العمر',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,

                        fontSize: 14,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'أنثى\n(S/D)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,

                        fontSize: 14,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'ذكر\n(S/D)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,

                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
                rows:
                    bpRanges
                        .map(
                          (range) => DataRow(
                            cells: [
                              DataCell(Text(range['عمر'])),
                              DataCell(
                                Text(range['أنثى'] ?? range['أنثى/ذكر']),
                              ),
                              DataCell(Text(range['ذكر'] ?? range['أنثى/ذكر'])),
                            ],
                          ),
                        )
                        .toList(),
              ),
              SizedBox(height: 30),
              Card(
                color: Colors.white,
                elevation: 9,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'احسب تصنيف ضغطك',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade900,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('الانقباضي (Systolic)'),
                      Slider(
                        value: systolic,
                        min: 50,
                        max: 200,
                        divisions: 150,
                        label: systolic.toInt().toString(),
                        activeColor: Colors.red.shade900,
                        onChanged: (v) => setState(() => systolic = v),
                      ),
                      Text('الانبساطي (Diastolic)'),
                      Slider(
                        value: diastolic,
                        min: 30,
                        max: 120,
                        divisions: 90,
                        label: diastolic.toInt().toString(),
                        activeColor: Colors.red.shade900,
                        onChanged: (v) => setState(() => diastolic = v),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: classifyBP,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade900,
                          padding: EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 40,
                          ),
                          shape: StadiumBorder(),
                        ),
                        child: Text(
                          'احسب',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      if (classification.isNotEmpty) ...[
                        SizedBox(height: 20),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: classColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            classification,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: classColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
