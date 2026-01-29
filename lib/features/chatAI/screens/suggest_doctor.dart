import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart' as intl;
import 'package:g_project/features/chatAI/models/message_model.dart';
import 'package:g_project/features/chatAI/screens/chat_bubble.dart';
import 'package:g_project/features/auth/service/storage_service.dart';

class ChatBotPage extends StatefulWidget {
  const ChatBotPage({Key? key}) : super(key: key);

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Message> _messages = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _messages.add(
          Message(
            text:
                "مرحباً بك!\n\nأنا هنا لمساعدتك في الوصول للطبيب المناسب بأسرع طريقة.\n\nأنا لست طبيباً ولا أقدم تشخيص طبي، لكن لو وصفتلي الأعراض أو المشكلة الصحية اللي بتواجهها، هقدر أقترحلك نوع العيادة المناسبة، وأعرضلك أقرب دكاترة متاحين وأقرب موعد حجز ممكن.\n\nابدأ دلوقتي واكتبلي إيه اللي حاسس بيه بالتفصيل عشان أساعدك صح",
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    });
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    final userText = _controller.text.trim();
    final userMessage = Message(
      text: userText,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() => _messages.add(userMessage));
    _getBotResponse(userText);

    _controller.clear();
    _scrollToBottom();
  }

  void _getBotResponse(String userText) async {
    final _storage = StorageService();
    final token = await _storage.getToken();

    // رسالة مؤقتة
    setState(() {
      _messages.add(
        Message(
          text: "جاري تحليل الأعراض...",
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse("http://back.stoneempireegypt.com/api/ai/suggest-doctors"),
        headers: {
          // 'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({"symptoms": userText}),
      );

      print("← Status: ${response.statusCode}");
      print("← Headers: ${response.headers}");
      print("← Body: ${response.body}");
      // print("STATUS: ${response.statusCode}");
      // print("BODY: ${response.body}");

      // حذف رسالة "جاري التحليل"
      setState(() {
        _messages.removeWhere((m) => m.text == "جاري تحليل الأعراض...");
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true) {
          final List<dynamic> docsJson = data["suggested_doctors"] ?? [];

          final List<SuggestedDoctor> doctors =
              docsJson.map((d) {
                final slot = d["next_available_slot"] ?? {};
                return SuggestedDoctor(
                  id: d["id"],
                  name: d["name"],
                  specialization: d["specialization"] ?? "",
                  department: d["department"] ?? "",
                  degree: d["degree"] ?? "",
                  rate:
                      (d["rate"] != null
                          ? double.tryParse(d["rate"].toString())
                          : 0.0) ??
                      0.0,
                  price: d["price"]?.toString() ?? "0",
                  phone: d["phone"],
                  imageUrl: d["image_url"],
                  nextAvailableSlot: NextAvailableSlot(
                    dayOfWeek: slot["day_of_week"] ?? "غير محدد",
                    startTime: slot["start_time"] ?? "09:00:00",
                    endTime: slot["end_time"] ?? "12:00:00",
                    type: slot["type"] ?? "clinic",
                  ),
                );
              }).toList();

          setState(() {
            _messages.add(
              Message(
                text:
                    "تم تحليل الأعراض بنجاح!\nبناءً على وصفك، أنصحك بزيارة عيادة:\n• ${(data["suggested_departments"] as List).join("\n• ")}\n\nوإليك أفضل الدكاترة المتاحين حاليًا:",
                isUser: false,
                timestamp: DateTime.now(),
                suggestedDoctors: doctors,
              ),
            );
          });
        } else {
          _showError();
        }
      } else {
        _showError();
      }
    } catch (e) {
      print("FLUTTER ERROR: $e");
      setState(() {
        _messages.removeWhere((m) => m.text == "جاري تحليل الأعراض...");
        _messages.add(
          Message(
            text: "خطأ تقني:\n$e",
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
    }

    _scrollToBottom();
  }

  void _showError() {
    setState(() {
      _messages.removeWhere((m) => m.text == "جاري تحليل الأعراض...");
      _messages.add(
        Message(
          text: "عذرًا، حدث خطأ في الاتصال. حاول مرة أخرى.",
          isUser: false,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_circle_right,
            color: Colors.white,
            size: 30,
          ),
        ),
        title: const Text("اقتراح طبيب"),
        backgroundColor: Color(0xFF11699C),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 2,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(message: _messages[index]);
              },
            ),
          ),
          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -2),
            blurRadius: 6,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: "اكتب هنا الأعراض أو سؤالك...",
                hintStyle: TextStyle(color: Colors.grey[800]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[200],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: _sendMessage,
            backgroundColor: Color(0xFF11699C),
            mini: true,
            child: const Icon(Icons.send, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
