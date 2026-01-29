import 'package:flutter/material.dart';
import 'package:g_project/features/auth/service/storage_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class PreviousLabResultsScreen extends StatefulWidget {
  const PreviousLabResultsScreen({super.key});

  @override
  State<PreviousLabResultsScreen> createState() =>
      _PreviousLabResultsScreenState();
}

class _PreviousLabResultsScreenState extends State<PreviousLabResultsScreen> {
  List<Map<String, dynamic>> labResults = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPreviousLabResults();
  }

  Future<void> fetchPreviousLabResults() async {
    try {
      final _storage = StorageService();
      final token = await _storage.getToken();

      if (token == null) {
        print("لا يوجد توكن، المستخدم لم يسجل الدخول");
        setState(() => isLoading = false);
        return;
      }

      final response = await http.get(
        Uri.parse('http://back.stoneempireegypt.com/api/test-results'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> data = decoded['data'];

        setState(() {
          labResults =
              data
                  .map((e) => {'date': e['result_date'], 'url': e['pdf_url']})
                  .toList();
          isLoading = false;
        });
      } else {
        print("فشل في تحميل التحاليل السابقة: ${response.body}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("حدث خطأ: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> openPdfFromUrl(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('❌ فشل فتح الرابط في المتصفح')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F8FF),
      appBar: AppBar(
        backgroundColor: Color(0xFFF0F8FF),
        automaticallyImplyLeading: false,
        title: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.cancel_sharp, color: Color(0xFF11699C), size: 30),
        ),
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator())
              : labResults.isEmpty
              ? Center(
                child: Text("لا توجد نتائج ", style: TextStyle(fontSize: 20)),
              )
              : ListView.builder(
                itemCount: labResults.length,
                itemBuilder: (context, index) {
                  final result = labResults[index];
                  final date = result['date'];
                  final url = result['url'];

                  return Card(
                    color: Colors.white,
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 9,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'تاريخ التحليل :',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF11699C),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '$date',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                          SizedBox(width: 20),
                          ElevatedButton.icon(
                            onPressed: () => openPdfFromUrl(url),
                            icon: Icon(
                              Icons.picture_as_pdf,
                              color: Color(0xFFFFFFFF),
                            ),
                            label: Text(
                              'تحميل',
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF11699C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
