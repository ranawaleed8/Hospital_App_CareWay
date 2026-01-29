import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

enum ActionType { call, map, email, emergency }

class ActionCardButton extends StatelessWidget {
  final ActionType type;
  final String value; // الرقم، الرابط، أو الإيميل
  final String? subject; // للإيميل فقط
  final String? body;
  final Color? color; // للإيميل فقط

  const ActionCardButton({
    super.key,
    required this.type,
    required this.value,
    this.subject,
    this.body,
    this.color,
  });

  Future<void> _handleAction() async {
    Uri uri;

    switch (type) {
      case ActionType.call:
      case ActionType.emergency:
        uri = Uri(scheme: 'tel', path: value);
        break;

      case ActionType.map:
        uri = Uri.parse(value); // هنا هنستخدم الرابط مباشرة
        break;

      case ActionType.email:
        uri = Uri(
          scheme: 'mailto',
          path: value,
          queryParameters: {
            if (subject != null) 'subject': subject!,
            if (body != null) 'body': body!,
          },
        );
        break;
    }

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw "Could not launch $uri";
    }
  }

  @override
  Widget build(BuildContext context) {
    IconData icon;
    String label;
    Color iconColor;

    switch (type) {
      case ActionType.call:
        icon = Icons.phone;
        label = "اتصل";
        iconColor = Color(0xFF11699C);
        break;

      case ActionType.map:
        icon = Icons.location_on;
        label = "الموقع";
        iconColor = Color(0xFF11699C);
        break;

      case ActionType.email:
        icon = Icons.email;
        label = "تواصل";
        iconColor = Color(0xFF11699C);
        break;

      case ActionType.emergency:
        icon = Icons.warning_amber_rounded;
        label = "الطوارئ";
        iconColor = Color(0xFF11699C);
        break;
    }

    return Card(
      color: Colors.white,
      elevation: 9,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), // 👈 نفس القوس
        side: const BorderSide(
          color: Color(0xFF11699C), // 👈 نفس اللون
          width: 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _handleAction,
        child: SizedBox(
          width: 100, // العرض ثابت
          height: 100, // الطول ثابت => كارد مربع
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: iconColor),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFE07930),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
