class Message {
  final String? text;
  final bool isUser;
  final DateTime timestamp;
  final List<SuggestedDoctor>? suggestedDoctors;

  Message({
    this.text,
    required this.isUser,
    required this.timestamp,
    this.suggestedDoctors,
  });
}

class SuggestedDoctor {
  final int id;
  final String name;
  final String specialization;
  final String department;
  final String degree;
  final double rate;
  final String price;
  final String? phone;
  final String? imageUrl;
  final NextAvailableSlot nextAvailableSlot;

  SuggestedDoctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.department,
    required this.degree,
    required this.rate,
    required this.price,
    this.phone,
    this.imageUrl,
    required this.nextAvailableSlot,
  });
}

class NextAvailableSlot {
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String type;

  NextAvailableSlot({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.type,
  });
}
