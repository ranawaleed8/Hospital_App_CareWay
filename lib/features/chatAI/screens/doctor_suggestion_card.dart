import 'package:flutter/material.dart';
import 'package:g_project/features/doctors/models/doctor_model.dart';
import 'package:g_project/features/doctors/screens/doctors_screens/doctor_details_screen.dart';
import 'package:g_project/features/chatAI/models/message_model.dart';

class DoctorSuggestionCard extends StatelessWidget {
  final SuggestedDoctor doctor;

  const DoctorSuggestionCard({Key? key, required this.doctor})
    : super(key: key);

  String _formatDay(String englishDay) {
    const daysMap = {
      'Saturday': 'السبت',
      'Sunday': 'الأحد',
      'Monday': 'الإثنين',
      'Tuesday': 'الثلاثاء',
      'Wednesday': 'الأربعاء',
      'Thursday': 'الخميس',
      'Friday': 'الجمعة',
    };
    return daysMap[englishDay] ?? englishDay;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // تحويل الدكتور لـ Doctor model اللي بيفهمه الـ DoctorDetailsScreen
        final doctorModel = Doctor(
          id: doctor.id.toString(),
          name: doctor.name,
          title: doctor.degree,
          type: DoctorType.all, // مش مهم هنا
          price: double.tryParse(doctor.price) ?? 0,
          avatarUrl: doctor.imageUrl ?? '',
          rating: doctor.rate,
          ratingCount: 0,
          departmentId: '',
          schedule: [], // مش محتاجينها هنا، هتتحمل في الصفحة
          reviews: [],
          phone: doctor.phone,
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DoctorDetailsScreen(doctor: doctorModel),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF9BC8E5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFF11699C).withOpacity(0.15),
                  backgroundImage:
                      (doctor.imageUrl != null && doctor.imageUrl!.isNotEmpty)
                          ? NetworkImage(doctor.imageUrl!)
                          : null,
                  child:
                      (doctor.imageUrl == null || doctor.imageUrl!.isEmpty)
                          ? Text(
                            doctor.name.isNotEmpty
                                ? doctor.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF11699C),
                            ),
                          )
                          : null,
                ),

                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        "${doctor.specialization} • ${doctor.department}",
                        style: TextStyle(color: Colors.grey[700], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 18),
                        Text(
                          " ${doctor.rate}",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Text(
                      "${doctor.price} ج.م",
                      style: const TextStyle(
                        color: Color(0xFF11699C),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  "أقرب ميعاد: ${_formatDay(doctor.nextAvailableSlot.dayOfWeek)} من ${doctor.nextAvailableSlot.startTime.substring(0, 5)}",
                  style: TextStyle(color: Colors.grey[700], fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF11699C),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "اضغط لعرض التفاصيل والحجز",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
