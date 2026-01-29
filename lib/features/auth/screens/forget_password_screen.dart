import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/screens/otp_screen.dart';
import 'package:g_project/features/auth/providers/auth_provider.dart';

class ForgetPasswordScreen extends ConsumerStatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  ConsumerState<ForgetPasswordScreen> createState() => _ForgetpassState();
}

class _ForgetpassState extends ConsumerState<ForgetPasswordScreen> {
  final formfield = GlobalKey<FormState>();
  final emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _sendEmail() async {
    if (!formfield.currentState!.validate()) return;

    final repo = ref.read(authRepositoryProvider);

    setState(() => _isLoading = true);

    try {
      final res = await repo.forgotPassword(emailController.text.trim());

      if (res.success) {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => OtpScreen(email: emailController.text.trim()),
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res.message ?? 'تم الإرسال بنجاح'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.message ?? 'حدث خطأ، حاول مرة أخرى'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل الاتصال بالسيرفر: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              children: [
                SizedBox(height: 20.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.cancel_sharp,
                      color: Color(0xFF11699C),
                      size: 30,
                    ),
                  ),
                ),
                SizedBox(height: 60.h),
                Center(
                  child: Image.asset(
                    'assets/images/pass.png',
                    width: 140,
                    height: 110,
                    fit: BoxFit.cover,
                  ),
                ),
                Center(
                  child: Text(
                    'نسيت كلمة المرور',
                    style: TextStyle(
                      fontSize: 28.sp,
                      color: const Color(0xFF11699C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Center(
                  child: Column(
                    children: [
                      Text(
                        "أدخل بريدك الإلكتروني",
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.black45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "سنرسل لك رمز تحقق",
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.black45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        "للتأكد من هويتك",
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.black45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40.h),
                Form(
                  key: formfield,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(80.r),
                      color: Color(0xFFDCDCDC),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 32.w,
                      vertical: 42.h,
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          keyboardType: TextInputType.emailAddress,
                          controller: emailController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "الرجاء إدخال البريد الإلكتروني";
                            }
                            if (!value.contains('@')) {
                              return "أدخل بريد إلكتروني صحيح";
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
                              borderSide: BorderSide(
                                color: Colors.grey.shade400,
                              ),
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
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF11699C),
                            ),

                            onPressed: _isLoading ? null : _sendEmail,
                            child:
                                _isLoading
                                    ? Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: const CircularProgressIndicator(),
                                    )
                                    : Text(
                                      "إرسال",
                                      style: TextStyle(
                                        color: Color(0xFFFFFFFF),
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
