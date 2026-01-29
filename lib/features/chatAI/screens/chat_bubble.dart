import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:g_project/features/chatAI/models/message_model.dart';
import 'doctor_suggestion_card.dart';

class ChatBubble extends StatelessWidget {
  final Message message;
  const ChatBubble({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          mainAxisAlignment:
              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // صورة/آيكونة المساعد الذكي (تظهر فقط لرسائل البوت)
            if (!isUser)
              const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.transparent,
                backgroundImage: AssetImage(
                  'assets/images/bot_avatar.png',
                ), // ضيفي الصورة دي في pubspec.yaml
                child: Icon(
                  Icons.smart_toy,
                  size: 30,
                  color: Color(0xFF607886),
                ),
              ),
            if (!isUser) const SizedBox(width: 8),

            // محتوى الرسالة
            Flexible(
              child: Column(
                crossAxisAlignment:
                    isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  // اسم المساعد (اختياري)
                  if (!isUser)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: 4,
                        left: 4,
                        right: 4,
                      ),
                      child: Text(
                        "المساعد الذكي",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                  // فقاعة النص
                  if (message.text != null && message.text!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color:
                            isUser ? const Color(0xFF11699C) : Colors.grey[200],
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(40),
                          topRight: const Radius.circular(40),
                          bottomLeft:
                              isUser
                                  ? const Radius.circular(40)
                                  : const Radius.circular(0),
                          bottomRight:
                              isUser
                                  ? const Radius.circular(0)
                                  : const Radius.circular(40),
                        ),
                      ),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.text!,
                            style: TextStyle(
                              color: isUser ? Colors.white : Colors.black87,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            intl.DateFormat('h:mm a').format(message.timestamp),
                            style: TextStyle(
                              fontSize: 11,
                              color: isUser ? Colors.white70 : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // كروت اقتراح الدكاترة
                  if (message.suggestedDoctors != null &&
                      message.suggestedDoctors!.isNotEmpty)
                    ...message.suggestedDoctors!
                        .map((doc) => DoctorSuggestionCard(doctor: doc))
                        .toList(),
                ],
              ),
            ),

            // آيكونة المستخدم
            if (isUser) const SizedBox(width: 8),
            if (isUser)
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFF607886),
                child: Text(
                  "أنا",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
