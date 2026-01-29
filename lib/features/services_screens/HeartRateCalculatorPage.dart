import 'package:flutter/material.dart';

class HeartRateCalculatorPage extends StatefulWidget {
  @override
  _HeartRateCalculatorPageState createState() =>
      _HeartRateCalculatorPageState();
}

class _HeartRateCalculatorPageState extends State<HeartRateCalculatorPage>
    with SingleTickerProviderStateMixin {
  double age = 30;
  String intensity = 'متوسطة';
  double targetMin = 0;
  double targetMax = 0;

  late AnimationController _animationController;
  late Animation<double> _animation;

  final Map<String, Map<String, dynamic>> intensities = {
    'خفيفة': {'factor': 0.6, 'range': '50-70%', 'color': Colors.red.shade300},
    'متوسطة': {'factor': 0.75, 'range': '70-85%', 'color': Colors.red.shade600},
    'عالية': {'factor': 0.85, 'range': '85-95%', 'color': Colors.red.shade900},
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
  }

  void calculate() {
    double maxHR = 220 - age;
    double factor = intensities[intensity]!['factor'];
    setState(() {
      targetMin = maxHR * (factor - 0.15);
      targetMax = maxHR * (factor + 0.05);
    });
    _animationController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = intensities[intensity]!['color'] as Color;

    return Scaffold(
      backgroundColor: Color(0xFFFFEBEB),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFEBEB),
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_circle_right,
            color: Colors.red.shade900,
            size: 30,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 9,
          color: Colors.white,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  // العنوان العلوي الجميل
                  Padding(
                    padding: EdgeInsets.only(top: 50),
                    child: Column(
                      children: [
                        Icon(
                          Icons.favorite,
                          size: 50,
                          color: Colors.red.shade900,
                        ),
                        SizedBox(height: 15),
                        Text(
                          'احسب ضربات القلب المستهدفة',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade900,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          'اعرف النطاق الأمثل لتمارينك',
                          style: TextStyle(fontSize: 16, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),

                  // الكارت الرئيسية
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          Colors.red.shade50.withOpacity(0.7),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.shade200.withOpacity(0.25),
                          blurRadius: 25,
                          offset: Offset(0, 10),
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(0.9),
                          blurRadius: 10,
                          offset: Offset(-5, -5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // العمر
                        Text(
                          "العمر: ${age.toInt()} سنة",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        SizedBox(height: 16),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.red.shade900,
                            thumbColor: Colors.red.shade900,
                            overlayColor: Colors.red.shade900.withOpacity(0.2),
                            thumbShape: RoundSliderThumbShape(
                              enabledThumbRadius: 14,
                            ),
                            overlayShape: RoundSliderOverlayShape(
                              overlayRadius: 28,
                            ),
                          ),
                          child: Slider(
                            value: age,
                            min: 10,
                            max: 100,
                            divisions: 90,
                            onChanged: (value) => setState(() => age = value),
                          ),
                        ),
                        SizedBox(height: 32),

                        // شدة التمرين
                        DropdownButtonFormField<String>(
                          value: intensity,
                          decoration: InputDecoration(
                            labelText: 'شدة التمرين',
                            suffixStyle: TextStyle(color: Colors.black),
                            prefixIcon: Icon(
                              Icons.fitness_center,
                              color: Colors.red.shade900,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: currentColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: Colors.red.shade900,
                                width: 2,
                              ),
                            ),
                          ),
                          items:
                              intensities.keys.map((String key) {
                                return DropdownMenuItem(
                                  value: key,
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 6,
                                        backgroundColor:
                                            intensities[key]!['color'],
                                      ),
                                      SizedBox(width: 12),
                                      Text(key),
                                    ],
                                  ),
                                );
                              }).toList(),
                          onChanged:
                              (value) => setState(() => intensity = value!),
                        ),
                        SizedBox(height: 40),

                        // زر الحساب
                        SizedBox(
                          width: 150,
                          height: 60,
                          child: ElevatedButton.icon(
                            onPressed: calculate,
                            icon: Icon(
                              Icons.calculate,
                              size: 22,
                              color: Colors.white,
                            ),
                            label: Text(
                              'احسب الآن',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade900,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              elevation: 8,
                              shadowColor: Colors.red.shade300,
                            ),
                          ),
                        ),
                        SizedBox(height: 30),

                        // نتيجة الحساب مع أنيميشن
                        if (targetMin > 0)
                          AnimatedBuilder(
                            animation: _animation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 0.8 + (_animation.value * 0.2),
                                child: Opacity(
                                  opacity: _animation.value,
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.red.shade400,
                                          Colors.red.shade900,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.red.shade700
                                              .withOpacity(0.4),
                                          blurRadius: 20,
                                          offset: Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          'نطاقك المستهدف',
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          '${targetMin.toInt()} - ${targetMax.toInt()}',
                                          style: TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          'نبضة في الدقيقة',
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.white70,
                                          ),
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          intensities[intensity]!['range'],
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        SizedBox(height: 16),
                                        Icon(
                                          Icons.favorite,
                                          size: 40,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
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
