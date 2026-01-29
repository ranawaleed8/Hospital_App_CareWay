enum DoctorType { all, specialist, consultant, professor, eConsult, unknown }

class Doctor {
  final String id;
  final String name;
  final String title; // degree
  final DoctorType type;
  final double price;
  final String avatarUrl;
  final double rating;
  final int ratingCount;
  final String departmentId;
  final List<ScheduleDay> schedule;
  final List<Review> reviews;
  final String? description;
  final String? phone;
  final String? specialization;

  Doctor({
    required this.id,
    required this.name,
    required this.title,
    required this.type,
    required this.price,
    required this.avatarUrl,
    required this.rating,
    required this.ratingCount,
    required this.departmentId,
    required this.schedule,
    required this.reviews,
    this.description,
    this.phone,
    this.specialization,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    DoctorType parseType(String degree) {
      switch (degree) {
        case 'اخصائي':
          return DoctorType.specialist;
        case 'استشاري':
          return DoctorType.consultant;
        case 'استاذ':
          return DoctorType.professor;
        case 'eConsult':
          return DoctorType.eConsult;
        default:
          return DoctorType.unknown;
      }
    }

    List<ScheduleDay> parseSchedule(List<dynamic>? appointments) {
      if (appointments == null) return [];
      return appointments.map((a) {
        final capacity = int.tryParse(a['capacity'] ?? '0') ?? 0;
        final booked = int.tryParse(a['booked_count'] ?? '0') ?? 0;
        final isRecurring = a['is_recurring']?.toString() == '1';

        return ScheduleDay(
          id: a['id'].toString(),
          label: a['day_of_week'] ?? '',
          startTime: a['start_time'] ?? '',
          endTime: a['end_time'] ?? '',
          capacity: capacity,
          bookedCount: booked,
          remainingSlots: (capacity - booked).clamp(0, capacity),
          isRecurring: isRecurring,
        );
      }).toList();
    }

    // List<Review> parseReviews(List<dynamic>? reviews) {
    //   if (reviews == null) return [];
    //   return reviews.map((r) {
    //     return Review(
    //       author: r['user_id']?.toString() ?? '',
    //       rating: double.tryParse(r['rate']?.toString() ?? '0') ?? 0,
    //       text: r['comment'] ?? '',
    //       date: DateTime.tryParse(r['created_at'] ?? '') ?? DateTime.now(),
    //     );
    //   }).toList();
    // }
    List<Review> parseReviews(List<dynamic>? reviews) {
      if (reviews == null) return [];
      return reviews.map((r) {
        return Review(
          author: r['user_id'] ?? '',
          rating: double.tryParse(r['rate'] ?? '0') ?? 0,
          text: r['comment'] ?? '',
          date: DateTime.parse(r['created_at']),
        );
      }).toList();
    }

    return Doctor(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      title: json['degree'] ?? '',
      type: parseType(json['degree'] ?? ''),
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      // avatarUrl: json['image_url'] ?? '',
      avatarUrl: json['image_url'],
      rating: double.tryParse(json['rate']?.toString() ?? '0') ?? 0.0,
      ratingCount: (json['reviews'] as List?)?.length ?? 0,
      departmentId: json['department_id']?.toString() ?? '',
      schedule: parseSchedule(json['available_appointments']),
      reviews: parseReviews(json['reviews']),
      description: json['description'],
      phone: json['phone'],
      specialization: json['specialization'],
    );
  }
}

/// مواعيد الطبيب
class ScheduleDay {
  final String id;
  final String label; // اليوم (مثلاً: Sunday)
  final String startTime;
  final String endTime;
  final int capacity; // عدد الحجوزات المسموح بها
  final int bookedCount; // عدد الحجوزات التي تمت بالفعل
  final int remainingSlots; // المتبقي من عدد الحجوزات
  final bool isRecurring; // هل الموعد ثابت كل أسبوع أم لا

  ScheduleDay({
    required this.id, // لازم تمرره
    required this.label,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.bookedCount,
    required this.remainingSlots,
    required this.isRecurring,
  });

  bool get hasAvailableSlots => remainingSlots > 0;

  String get timeRange => "$startTime - $endTime";
}

/// مراجعات المرضى
class Review {
  final String author;
  final double rating;
  final String text;
  final DateTime date;

  Review({
    required this.author,
    required this.rating,
    required this.text,
    required this.date,
  });
}
