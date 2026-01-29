import 'package:flutter/material.dart';
import 'dart:ui'; // لازم لـ ImageFilter.blur

class WaterCalculatorPage extends StatefulWidget {
  @override
  _WaterCalculatorPageState createState() => _WaterCalculatorPageState();
}

class _WaterCalculatorPageState extends State<WaterCalculatorPage>
    with TickerProviderStateMixin {
  double weight = 70;
  double activityLevel = 1.0;
  double temperature = 25;
  double waterNeeded = 0;

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _animationController.forward();
  }

  void calculateWater() {
    setState(() {
      double base = weight * 30;
      double tempFactor = temperature > 30 ? (temperature - 30) * 20 : 0;
      waterNeeded = (base + tempFactor) * activityLevel;
      _animationController.reset();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    calculateWater();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_circle_right, color: Colors.white, size: 28),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.2),
          ),
        ),
        title: Text("حاسبة كمية المياه اليومية"),
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.cyan.shade700, Colors.teal.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.cyan.shade50, Colors.teal.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                // Input Card مع تأثير Glass خفيف وبسيط
                Expanded(
                  flex: 7,
                  child: Container(
                    margin: EdgeInsets.only(top: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionTitle("وزنك"),
                                _buildSlider(
                                  value: weight,
                                  min: 30,
                                  max: 150,
                                  divisions: 120,
                                  label: "${weight.toInt()} كجم",
                                  color: Colors.cyan.shade900,
                                  onChanged: (v) => setState(() => weight = v),
                                ),

                                SizedBox(height: 10),
                                _buildSectionTitle("درجة الحرارة اليوم"),
                                _buildSlider(
                                  value: temperature,
                                  min: 15,
                                  max: 45,
                                  divisions: 30,
                                  label: "${temperature.toInt()}°م",
                                  color: Colors.orange,
                                  onChanged:
                                      (v) => setState(() => temperature = v),
                                ),

                                SizedBox(height: 10),

                                _buildSectionTitle("مستوى النشاط"),
                                ...[
                                  {"value": 1.0, "text": "عادي (مكتبي)"},
                                  {"value": 1.3, "text": "رياضة متوسطة"},
                                  {
                                    "value": 1.6,
                                    "text": "رياضة شديدة أو شغل بدني",
                                  },
                                ].map(
                                  (item) => RadioListTile<double>(
                                    value: item["value"] as double,
                                    groupValue: activityLevel,
                                    onChanged:
                                        (v) =>
                                            setState(() => activityLevel = v!),
                                    title: Text(item["text"] as String),
                                    activeColor: Colors.teal.shade700,
                                    // dense: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 30),

                // Result Card مع أنيميشن
                Expanded(
                  flex: 2,
                  child: ScaleTransition(
                    scale: _animation,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        gradient: LinearGradient(
                          colors: [Colors.cyan.shade600, Colors.teal.shade700],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.teal.shade900.withOpacity(0.4),
                            blurRadius: 25,
                            offset: Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.water_drop,
                                    size: 40,
                                    color: Colors.white,
                                  ),
                                  Text(
                                    "تحتاج اليوم",
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(width: 10),
                              Text(
                                "${(waterNeeded / 1000).toStringAsFixed(1)} لتر",
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Text(
                            "≈ ${(waterNeeded / 250).round()} كوباية (250 مل)",
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade800,
      ),
    );
  }

  Widget _buildSlider({
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String label,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            thumbColor: color,
            overlayColor: color.withOpacity(0.2),
            valueIndicatorColor: color,
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            label: label,
            onChanged: onChanged,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color, // هنا استخدمنا color مباشرة (بدون shade700)
          ),
        ),
      ],
    );
  }
}
