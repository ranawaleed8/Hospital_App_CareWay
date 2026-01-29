// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// class BookingScreen extends StatefulWidget {
//   final String doctorName;
//   final String doctorImage;
//
//   const BookingScreen({
//     super.key,
//     required this.doctorName,
//     required this.doctorImage,
//   });
//
//   @override
//   State<BookingScreen> createState() => _BookingScreenState();
// }
//
// class _BookingScreenState extends State<BookingScreen> {
//   String? selectedDay;
//   String? selectedTime;
//   String? bookingMethod;
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController notesController = TextEditingController();
//
//   final Map<String, List<String>> availableSlots = {
//     "الجمعة 9 أغسطس": ["10:00 ص", "11:00 ص", "12:00 م"],
//     "الأحد 11 أغسطس": ["1:00 م", "2:00 م", "3:00 م"],
//     "الثلاثاء 13 أغسطس": ["9:00 ص", "10:30 ص", "12:30 م"],
//   };
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('حجز موعد')),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16.w),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 CircleAvatar(
//                   radius: 30.r,
//                   backgroundImage: NetworkImage(widget.doctorImage),
//                 ),
//                 SizedBox(width: 12.w),
//                 Text(
//                   widget.doctorName,
//                   style: TextStyle(
//                     fontSize: 18.sp,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 24.h),
//             Text(
//               "اختيار اليوم",
//               style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 8.h),
//             Wrap(
//               spacing: 8.w,
//               children:
//                   availableSlots.keys.map((day) {
//                     final isSelected = selectedDay == day;
//                     return ChoiceChip(
//                       label: Text(day),
//                       selected: isSelected,
//                       onSelected: (_) {
//                         setState(() {
//                           selectedDay = day;
//                           selectedTime = null;
//                         });
//                       },
//                     );
//                   }).toList(),
//             ),
//             SizedBox(height: 24.h),
//             if (selectedDay != null) ...[
//               Text("اختيار الوقت", style: TextStyle(fontSize: 16.sp)),
//               SizedBox(height: 8.h),
//               Wrap(
//                 spacing: 8.w,
//                 children:
//                     availableSlots[selectedDay]!.map((time) {
//                       final isSelected = selectedTime == time;
//                       return ChoiceChip(
//                         label: Text(time),
//                         selected: isSelected,
//                         onSelected: (_) {
//                           setState(() {
//                             selectedTime = time;
//                           });
//                         },
//                       );
//                     }).toList(),
//               ),
//               SizedBox(height: 24.h),
//             ],
//             TextField(
//               controller: nameController,
//               decoration: const InputDecoration(labelText: 'اسم المريض'),
//             ),
//             SizedBox(height: 16.h),
//             TextField(
//               controller: phoneController,
//               keyboardType: TextInputType.phone,
//               decoration: const InputDecoration(labelText: 'رقم الهاتف'),
//             ),
//             SizedBox(height: 16.h),
//             TextField(
//               controller: notesController,
//               maxLines: 3,
//               decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)'),
//             ),
//             SizedBox(height: 24.h),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed:
//                     selectedDay != null && selectedTime != null
//                         ? () {
//                           Navigator.pushNamed(
//                             context,
//                             '/confirm-booking',
//                             arguments: {
//                               'doctorName': widget.doctorName,
//                               'doctorImage': widget.doctorImage,
//                               'selectedDay': selectedDay,
//                               'selectedTime': selectedTime,
//                               'patientName': nameController.text,
//                               'phone': phoneController.text,
//                               'notes': notesController.text,
//                             },
//                           );
//                         }
//                         : null,
//                 child: const Text("متابعة تأكيد الحجز"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
