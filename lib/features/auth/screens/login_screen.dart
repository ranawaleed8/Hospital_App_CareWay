import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/providers/auth_provider.dart';
import 'package:g_project/features/auth/screens/forget_password_screen.dart';
import 'package:g_project/features/auth/screens/register_screen.dart';
import 'package:g_project/features/home/screens/home_screen.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:g_project/core/secure_storage.dart';
import 'package:g_project/features/auth/screens/EnableBiometricScreen.dart';
import 'package:g_project/features/auth/service/biometric_service.dart';
import 'package:g_project/features/home/layout.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final formfield = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  bool passToggle = true;
  bool rememberMe = false;

  @override
  void initState() {
    super.initState();
    loadSavedLogin();
  }

  Future<void> _loginWithBiometric(BuildContext context) async {
    final auth = LocalAuthentication();
    final prefs = await SharedPreferences.getInstance();

    final canCheck = await auth.canCheckBiometrics;
    final enabled = prefs.getBool('biometricEnabled') ?? false;

    if (canCheck && enabled) {
      bool authenticated = await auth.authenticate(
        localizedReason: 'سجل الدخول باستخدام بصمتك',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (authenticated) {
        final email = prefs.getString('email');
        final password = prefs.getString('password');
        final fcmToken = await FirebaseMessaging.instance.getToken();

        if (email != null && password != null) {
          emailController.text = email;
          passController.text = password;
          await loginUser(fcmToken!);
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('فشل التحقق من البصمة')));
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('جهازك لا يدعم البصمة')));
    }
  }

  Future<void> loadSavedLogin() async {
    final repo = ref.read(authRepositoryProvider);
    final savedUserJson = await repo.getUserJson();
    final token = await repo.getToken();
    final fcmToken = await FirebaseMessaging.instance.getToken();

    if (savedUserJson != null && token != null) {
      final user = jsonDecode(savedUserJson);
      setState(() {
        emailController.text = user["email"] ?? "";
        rememberMe = true;
      });

      // تسجيل دخول تلقائي
      await loginUser(fcmToken!);
    }
  }

  Future<void> loginUser(String fcmToken) async {
    final notifier = ref.read(authStateProvider.notifier);

    await notifier.login(
      emailController.text.trim(),
      passController.text.trim(),
      fcmToken,
    );

    final state = ref.read(authStateProvider);

    state.when(
      data: (res) async {
        if (res != null && res.success) {
          // حفظ التوكن
          await SecureStorage.setToken(res.token ?? '');

          // حفظ البريد وكلمة المرور في حال اختيار "تذكرني"
          if (rememberMe) {
            await SecureStorage.setEmail(emailController.text.trim());
            await SecureStorage.setPassword(passController.text.trim());
          }

          // حفظ علامة أن المستخدم سجل مسبقًا
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedBefore', true);

          // ✅ تحقق مما إذا كانت البصمة مفعلة مسبقًا
          final biometricEnabled =
              await SecureStorage.isBiometricEnabled() ?? false;

          if (!biometricEnabled) {
            // 👇 أول مرة → افتح صفحة تفعيل البصمة
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const EnableBiometricScreen()),
            );
          } else {
            // 👇 البصمة مفعلة مسبقًا → روح للصفحة الرئيسية
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomeLayout(), // غيّريها حسب صفحتك
              ),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res?.message ?? "فشل تسجيل الدخول"),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      loading: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("جاري تسجيل الدخول...")));
      },
      error: (e, st) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("خطأ في الاتصال بالسيرفر"),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  Future<void> loginUserWithCredentials(
    String email,
    String password,
    String fcmToken,
  ) async {
    final notifier = ref.read(authStateProvider.notifier);

    await notifier.login(email.trim(), password.trim(), fcmToken);

    final state = ref.read(authStateProvider);

    state.when(
      data: (res) async {
        if (res != null && res.success) {
          await SecureStorage.setToken(res.token ?? '');
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedBefore', true);

          final biometricEnabled =
              await SecureStorage.isBiometricEnabled() ?? false;

          if (!biometricEnabled) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const EnableBiometricScreen()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeLayout()),
            );
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res?.message ?? "فشل تسجيل الدخول"),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      loading: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("جاري تسجيل الدخول...")));
      },
      error: (e, st) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("خطأ في الاتصال بالسيرفر"),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFD4E6FF),
      body: Stack(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.49,
            width: double.infinity,
            child: Image.asset(AppImages.login, fit: BoxFit.cover),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.55,
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(80),
                  topRight: Radius.circular(80),
                ),
                border: Border(
                  top: BorderSide(
                    color: Color(0xFF11699C), // لون الإطار
                    width: 3, // سمك الإطار
                  ),
                ),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formfield,
                  child: Column(
                    children: [
                      const SizedBox(height: 35),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(
                          color: const Color(0xFF1F2D3D),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "البريد الإلكتروني مطلوب";
                          }
                          if (!value.contains('@'))
                            return "أدخل بريد إلكتروني صحيح";
                          return null;
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 16.h,
                            horizontal: 16.w,
                          ),
                          hintText: "البريد الإلكتروني",
                          hintStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: const Color(0x7A050D26),
                          ),
                          prefixIcon: const Icon(
                            Icons.email,
                            color: Color(0xFF11699C),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Color(0xC811699C),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      TextFormField(
                        controller: passController,
                        obscureText: passToggle,
                        style: TextStyle(
                          color: const Color(0xFF1F2D3D),
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "كلمة المرور مطلوبة";
                          }
                          if (value.length < 8) {
                            return "كلمة المرور يجب أن تكون 8 أحرف على الأقل";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 16.h,
                            horizontal: 16.w,
                          ),
                          hintText: "كلمة المرور",
                          hintStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                            color: const Color(0x7A050D26),
                          ),
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: Color(0xFF11699C),
                          ),
                          suffixIcon: InkWell(
                            onTap:
                                () => setState(() => passToggle = !passToggle),
                            child: Icon(
                              passToggle
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0x943C5A6E),
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(color: Colors.grey.shade400),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Color(0xC811699C),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Checkbox(
                            value: rememberMe,
                            activeColor: const Color(0xFF11699C),
                            onChanged: (value) {
                              setState(() {
                                rememberMe = value ?? false;
                              });
                            },
                          ),
                          const Text(
                            "تذكرني",
                            style: TextStyle(
                              color: Color(0xFF11699C),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ForgetPasswordScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "نسيت كلمة المرور؟",
                              style: TextStyle(
                                color: Color(0xB511699C),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      isLoading
                          ? const CircularProgressIndicator(
                            color: Color(0xFF11699C),
                          )
                          : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF11699C),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(40),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 70,
                                vertical: 10,
                              ),
                            ),
                            onPressed: () async {
                              if (formfield.currentState!.validate()) {
                                // 🔥 1) جيبي FCM Token
                                final fcmToken =
                                    await FirebaseMessaging.instance.getToken();

                                // 🔥 2) ابعتيه للّوجين
                                loginUser(fcmToken!);
                              }
                            },
                            child: Text(
                              "تسجيل الدخول",
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      SizedBox(height: 15.h),
                      FutureBuilder<bool>(
                        future: SecureStorage.isBiometricEnabled(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return const SizedBox.shrink();
                          final enabled = snapshot.data ?? false;
                          if (!enabled) return const SizedBox.shrink();

                          return ElevatedButton.icon(
                            onPressed: () async {
                              // نقوم بالمصادقة بالبصمة ثم نعمل login باستخدامcredentials المحفوظة
                              final biometricOk = await BiometricService()
                                  .authenticate(
                                    reason: 'سجّل الدخول باستخدام بصمتك',
                                    biometricOnly: true,
                                  );

                              if (biometricOk) {
                                final email = await SecureStorage.getEmail();
                                final fcmToken =
                                    await FirebaseMessaging.instance.getToken();
                                final password =
                                    await SecureStorage.getPassword();
                                if (email != null && password != null) {
                                  await loginUserWithCredentials(
                                    email,
                                    password,
                                    fcmToken!,
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'لا توجد بيانات محفوظة للبريد أو كلمة السر',
                                      ),
                                    ),
                                  );
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('فشل التحقق بالبصمة'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.fingerprint,
                              color: Colors.white,
                              size: 25,
                            ),
                            label: const Text(
                              'تسجيل الدخول بالبصمة',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF11699C),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(40),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 30,
                                vertical: 12,
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "ليس لديك حساب؟ ",
                            style: TextStyle(
                              color: Color(0xA111699C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              "إنشاء حساب",
                              style: TextStyle(
                                color: Color(0xFFE07930),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
