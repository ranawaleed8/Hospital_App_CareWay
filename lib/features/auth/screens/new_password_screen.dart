import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/providers/auth_provider.dart';
import 'package:g_project/features/auth/screens/login_screen.dart';
import 'package:g_project/main.dart';
import 'welcome_screen.dart';

class NewPasswordScreen extends ConsumerStatefulWidget {
  final String email;
  final String otp;

  const NewPasswordScreen({super.key, required this.email, required this.otp});

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  void _submitNewPassword() {
    if (!formKey.currentState!.validate()) return;

    ref
        .read(authStateProvider.notifier)
        .resetPassword(
          widget.email,
          passwordController.text.trim(),
          confirmController.text.trim(),
          widget.otp,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    ref.listen(authStateProvider, (previous, next) {
      next.whenOrNull(
        data: (res) {
          if (res?.success == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(res?.message ?? 'تم تغيير كلمة المرور بنجاح'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          } else if (res?.success == false) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  res?.message ?? 'حدث خطأ أثناء تغيير كلمة المرور',
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        error: (e, st) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
          );
        },
      );
    });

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
                SizedBox(height: 70.h),
                Center(
                  child: Image.asset(
                    'assets/images/pass.png',
                    width: 140,
                    height: 110,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 10.h),
                Center(
                  child: Text(
                    'كلمة مرور جديدة',
                    style: TextStyle(
                      fontSize: 28.sp,
                      color: Color(0xFF11699C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Form(
                  key: formKey,
                  child: Container(
                    margin: EdgeInsets.only(top: 30.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 32.w,
                      vertical: 42.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(80.r),
                      color: Colors.white,
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: passwordController,
                          obscureText: !isPasswordVisible,
                          validator: (value) {
                            if (value == null || value.length < 6) {
                              return 'أدخل كلمة مرور مكونة من 6 أحرف على الأقل';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: "كلمة المرور الجديدة",
                            prefixIcon: const Icon(
                              Icons.lock,
                              color: Color(0xFFFF8C38),
                            ),
                            suffixIcon: InkWell(
                              onTap:
                                  () => setState(
                                    () =>
                                        isPasswordVisible = !isPasswordVisible,
                                  ),
                              child: Icon(
                                isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        TextFormField(
                          controller: confirmController,
                          obscureText: !isConfirmPasswordVisible,
                          validator: (value) {
                            if (value != passwordController.text) {
                              return 'كلمتا المرور غير متطابقتين';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            hintText: "تأكيد كلمة المرور",
                            prefixIcon: const Icon(
                              Icons.lock,
                              color: Color(0xFFFF8C38),
                            ),
                            suffixIcon: InkWell(
                              onTap:
                                  () => setState(
                                    () =>
                                        isConfirmPasswordVisible =
                                            !isConfirmPasswordVisible,
                                  ),
                              child: Icon(
                                isConfirmPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 30.h),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF8C38),
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed:
                                authState.isLoading ? null : _submitNewPassword,
                            child:
                                authState.isLoading
                                    ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                    : Text(
                                      "تغيير كلمة المرور",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
