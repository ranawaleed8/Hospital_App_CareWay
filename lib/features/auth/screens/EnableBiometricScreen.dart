import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:g_project/features/auth/service/biometric_service.dart';
import 'package:g_project/core/secure_storage.dart';
import 'package:g_project/features/home/layout.dart';

class EnableBiometricScreen extends StatefulWidget {
  const EnableBiometricScreen({Key? key}) : super(key: key);

  @override
  State<EnableBiometricScreen> createState() => _EnableBiometricScreenState();
}

class _EnableBiometricScreenState extends State<EnableBiometricScreen> {
  final BiometricService _biometricService = BiometricService();
  bool _isChecking = false;
  bool _biometricAvailable = false;
  List<BiometricType> _availableTypes = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final canCheck = await _biometricService.canCheckBiometrics();
    final types = await _biometricService.getAvailableBiometrics();
    setState(() {
      _biometricAvailable = canCheck && types.isNotEmpty;
      _availableTypes = types;
    });

    // إذا كانت مُفعّلة سابقًا نفّذ التحقق فورًا
    final enabled = await SecureStorage.isBiometricEnabled();
    if (enabled) {
      _authenticateAndProceed();
    }
  }

  Future<void> _authenticateAndProceed() async {
    setState(() => _isChecking = true);

    final ok = await _biometricService.authenticate(
      reason: 'سجّل الدخول باستخدام بصمتك أو Face ID',
      biometricOnly: true,
    );

    setState(() => _isChecking = false);

    if (ok && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeLayout()),
        (route) => false,
      );
    } else if (!ok) {
      _showFallbackDialog();
    }
  }

  void _showFallbackDialog() {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text(
              'فشل التحقق',
              style: TextStyle(color: Color(0xFF11699C)),
            ),
            content: const Text(
              'لم يتم التعرف على بصمتك. هل تريد المحاولة مرة أخرى أو استخدام البريد وكلمة المرور؟',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _authenticateAndProceed();
                },
                child: const Text(
                  'حاول مرة أخرى',
                  style: TextStyle(color: Color(0xFF11699C)),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeLayout()),
                    (r) => false,
                  );
                },
                child: const Text(
                  'تسجيل يدوي',
                  style: TextStyle(color: Color(0xFF11699C)),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _onEnablePressed() async {
    if (!_biometricAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هذا الجهاز لا يدعم البصمة أو Face ID')),
      );
      return;
    }

    setState(() => _isChecking = true);
    final ok = await _biometricService.authenticate(
      reason: 'ضعي بصمتك لتفعيل تسجيل الدخول بالبصمة',
      biometricOnly: true,
    );
    setState(() => _isChecking = false);

    if (ok) {
      await SecureStorage.setBiometricEnabled(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ تم تفعيل تسجيل الدخول بالبصمة')),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeLayout()),
        (route) => false,
      );
    } else {
      _showFallbackDialog();
    }
  }

  @override
  Widget build(BuildContext context) {
    final supportsFace =
        _availableTypes.contains(BiometricType.face) ||
        _availableTypes.contains(BiometricType.strong);

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.cancel_sharp, color: Color(0xFF11699C)),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              SizedBox(height: 150),
              // Lottie animation (أضيفي ملف lottie أو استخدمي URL)
              SizedBox(
                height: 180,
                child: Lottie.asset(
                  'assets/lotti/fingerprint.json',
                  repeat: true,
                  // إن لم يكن لديك الملف، استبدليه بـ Lottie.network(...)
                ),
              ),

              Text(
                supportsFace
                    ? 'فعّل Face ID أو البصمة للدخول السريع'
                    : 'فعّل البصمة للدخول السريع',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              if (_isChecking)
                const CircularProgressIndicator(color: Color(0xFF11699C)),
              if (!_isChecking) ...[
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _onEnablePressed,
                  icon: const Icon(
                    Icons.fingerprint,
                    color: Colors.white,
                    size: 25,
                  ),
                  label: const Text(
                    'تفعيل البصمة',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF11699C),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    // تخطي التفعيل والذهاب للصفحة الرئيسية
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeLayout()),
                      (route) => false,
                    );
                  },
                  child: const Text(
                    'لاحقًا',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF11699C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
