import 'package:flutter/material.dart';

class InfantGrowthTablePage extends StatelessWidget {
  final List<Map<String, String>> growthData = [
    {
      'الشهر': '0',
      'الوزن': '2.5-4.0 كجم',
      'الطول': '45-55 سم',
      'محيط الرأس': '32-37 سم',
    },
    {
      'الشهر': '1',
      'الوزن': '3.4-5.5 كجم',
      'الطول': '52-58 سم',
      'محيط الرأس': '35-39 سم',
    },
    {
      'الشهر': '2',
      'الوزن': '4.2-6.5 كجم',
      'الطول': '55-62 سم',
      'محيط الرأس': '37-41 سم',
    },
    {
      'الشهر': '3',
      'الوزن': '4.8-7.2 كجم',
      'الطول': '58-65 سم',
      'محيط الرأس': '38-42 سم',
    },
    {
      'الشهر': '4',
      'الوزن': '5.3-7.8 كجم',
      'الطول': '60-67 سم',
      'محيط الرأس': '39-43 سم',
    },
    {
      'الشهر': '5',
      'الوزن': '5.7-8.3 كجم',
      'الطول': '62-69 سم',
      'محيط الرأس': '40-44 سم',
    },
    {
      'الشهر': '6',
      'الوزن': '6.0-8.8 كجم',
      'الطول': '64-71 سم',
      'محيط الرأس': '41-45 سم',
    },
    {
      'الشهر': '7',
      'الوزن': '6.3-9.2 كجم',
      'الطول': '65-73 سم',
      'محيط الرأس': '42-46 سم',
    },
    {
      'الشهر': '8',
      'الوزن': '6.5-9.6 كجم',
      'الطول': '67-74 سم',
      'محيط الرأس': '42-46 سم',
    },
    {
      'الشهر': '9',
      'الوزن': '6.8-10.0 كجم',
      'الطول': '68-76 سم',
      'محيط الرأس': '43-47 سم',
    },
    {
      'الشهر': '10',
      'الوزن': '7.0-10.3 كجم',
      'الطول': '69-77 سم',
      'محيط الرأس': '43-47 سم',
    },
    {
      'الشهر': '11',
      'الوزن': '7.2-10.6 كجم',
      'الطول': '70-78 سم',
      'محيط الرأس': '44-48 سم',
    },
    {
      'الشهر': '12',
      'الوزن': '7.4-10.9 كجم',
      'الطول': '71-80 سم',
      'محيط الرأس': '44-48 سم',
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
        title: Text('جدول نمو الرضيع'),
        backgroundColor: Colors.pink.shade100,
        foregroundColor: Colors.white,
      ),
      body: Container(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Card(
              elevation: 9,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical, // لو البيانات كتير عموديًا
                    child: DataTable(
                      headingRowHeight: 52,
                      dataRowHeight: 56,
                      columnSpacing: 20,
                      horizontalMargin: 20,
                      headingTextStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontSize: 13.5,
                      ),
                      dataTextStyle: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                      headingRowColor: WidgetStateProperty.all(
                        Colors.blue.shade900, // لون هيدر أنيق وعصري جدًا
                      ),
                      border: TableBorder.all(
                        color: Colors.white,
                        width: 1,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      rows:
                          growthData.asMap().entries.map((entry) {
                            int index = entry.key;
                            var data = entry.value;
                            return DataRow(
                              color: WidgetStateProperty.all(
                                index.isEven
                                    ? Colors.blue.shade50
                                    : Colors.white,
                              ),
                              cells: [
                                DataCell(Text(data['الشهر'] ?? '\n')),
                                DataCell(Text(data['الوزن'] ?? '\n')),
                                DataCell(Text(data['الطول'] ?? '\n')),
                                DataCell(Text(data['محيط الرأس'] ?? '\n')),
                              ],
                            );
                          }).toList(),
                      columns: const [
                        DataColumn(label: Text('الشهر')),
                        DataColumn(label: Text('الوزن (كجم)')),
                        DataColumn(label: Text('الطول (سم)')),
                        DataColumn(label: Text('محيط الرأس (سم)')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
