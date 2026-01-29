import 'package:flutter/material.dart';

class SearchBarRedirect extends StatelessWidget {
  final String hintText;
  final VoidCallback onTap;

  const SearchBarRedirect({
    super.key,
    required this.hintText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // لما المستخدم يضغط
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: Color(0xFF11699C)),
            const SizedBox(width: 10),
            Text(
              hintText,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            // Optional: زر مسح أو شيء تاني
          ],
        ),
      ),
    );
  }
}
