import 'package:flutter/material.dart';

class AssetImageButton extends StatelessWidget {
  final String imagePath; // مسار الصورة من assets
  final String title; // عنوان الزر
  final VoidCallback onTap; // وظيفة عند الضغط
  final double borderRadius;
  final double elevation;
  final double width;
  final double height;
  final Color overlayColor; // لون الطبقة الشفافة
  final double overlayOpacity;
  final TextStyle? titleStyle;

  const AssetImageButton({
    Key? key,
    required this.imagePath,
    required this.title,
    required this.onTap,
    this.borderRadius = 20,
    this.elevation = 8.0,
    this.width = 150,
    this.height = 100.0,
    this.overlayColor = const Color(0xFF11699C),
    this.overlayOpacity = 0.1,
    this.titleStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textStyle =
        titleStyle ??
        Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Color(0xFF0B3C56),
          fontWeight: FontWeight.bold,
          fontSize: 15,
        );

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        elevation: elevation,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Container(
              // decoration: BoxDecoration(
              //   border: Border.all(
              //     color: const Color(0xFF11699C), // لون الإطار (تقدري تغيريه)
              //     width: 3, // سمك الإطار
              //   ),
              // ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(imagePath, fit: BoxFit.contain),
                  Container(color: overlayColor.withOpacity(overlayOpacity)),
                  Center(
                    child: Text(
                      title,
                      style: textStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
