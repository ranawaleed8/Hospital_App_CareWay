import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/screens/new_password_screen.dart';
import 'package:g_project/features/auth/providers/auth_provider.dart';
import 'package:sms_autofill/sms_autofill.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String email;

  const OtpScreen({super.key, required this.email});

  @override
  ConsumerState<OtpScreen> createState() => _OtpState();
}

class _OtpState extends ConsumerState<OtpScreen> {
  String? errorMessage;
  final TextEditingController _controller = TextEditingController();

  Future<void> _verifyOtpWithCode(String otp) async {
    if (otp.length != 4 || otp.contains(RegExp(r'[^0-9]'))) {
      setState(() {
        errorMessage = 'من فضلك أدخل كود مكون من 4 أرقام صحيحة';
      });
      return;
    }

    final authNotifier = ref.read(authStateProvider.notifier);

    try {
      await authNotifier.validateOtp(widget.email, otp);
      final state = ref.read(authStateProvider);

      state.when(
        data: (res) {
          if (res?.success == true) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => NewPasswordScreen(email: widget.email, otp: otp),
              ),
            );
          } else {
            setState(() {
              errorMessage = res?.message ?? 'الكود غير صحيح';
            });
          }
        },
        error: (e, _) {
          setState(() {
            errorMessage = e.toString();
          });
        },
        loading: () {},
      );
    } catch (e) {
      setState(() {
        errorMessage = 'حدث خطأ: $e';
      });
    }
  }

  Future<void> _resendOtp() async {
    final authNotifier = ref.read(authStateProvider.notifier);

    try {
      await authNotifier.forgotPassword(widget.email);

      final state = ref.read(authStateProvider);
      state.when(
        data: (res) {
          if (res?.success == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(res?.message ?? 'تم إرسال الكود مرة أخرى'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            setState(() {
              errorMessage = res?.message ?? 'فشل في إعادة الإرسال';
            });
          }
        },
        error: (e, _) {
          setState(() {
            errorMessage = e.toString();
          });
        },
        loading: () {},
      );
    } catch (e) {
      setState(() {
        errorMessage = 'حدث خطأ: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authStateProvider);
    final isLoading = state.isLoading;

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
                SizedBox(height: 10.h),
                Center(
                  child: Text(
                    'التحقق',
                    style: TextStyle(
                      fontSize: 28.sp,
                      color: Color(0xFF11699C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Center(
                  child: Text(
                    "أدخل رمز التحقق المكون من 4 أرقام",
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(80.r),
                    color: Color(0xC8FFFFFF),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 32.w,
                    vertical: 42.h,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: MediaQuery.sizeOf(context).width,
                        height: 60.h,
                        child: PinFieldAutoFill(
                          // controller: _controller,
                          codeLength: 4,
                          keyboardType: TextInputType.number,
                          decoration: BoxLooseDecoration(
                            strokeColorBuilder: const FixedColorBuilder(
                              Color(0xFF11699C),
                            ),
                            gapSpace: 10.w,
                            strokeWidth: 1.5,
                            radius: Radius.circular(10.r),
                            textStyle: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          onCodeChanged: (code) {
                            if (code != null && code.length == 4) {
                              setState(() {
                                errorMessage = null;
                              });
                              _verifyOtpWithCode(
                                code,
                              ); // هنا بيتحقق أوتوماتيك لما تدخلي ٤ أرقام
                            }
                          },
                          // onCodeSubmitted: (code) {
                          //   _verifyOtpWithCode(code);
                          // },
                        ),
                      ),

                      if (errorMessage != null) ...[
                        SizedBox(height: 15.h),
                        Text(
                          errorMessage!,
                          style: TextStyle(color: Colors.red, fontSize: 14.sp),
                        ),
                      ],
                      SizedBox(height: 30.h),
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        color: const Color(0xFFFF8C38),
                        child:
                            isLoading
                                ? const Padding(
                                  padding: EdgeInsets.all(12.0),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                )
                                : TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 50,
                                      vertical: 6,
                                    ),
                                  ),
                                  onPressed:
                                      isLoading
                                          ? null
                                          : () {
                                            _verifyOtpWithCode(
                                              _controller.text.trim(),
                                            );
                                          },
                                  child: Text(
                                    "تحقق",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                Center(
                  child: Column(
                    children: [
                      Text(
                        "لم يصلك الكود؟",
                        style: TextStyle(
                          fontSize: 18.sp,
                          color: Colors.black45,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 5),
                      TextButton(
                        onPressed: isLoading ? null : _resendOtp,
                        child: Text(
                          "إعادة إرسال الكود",
                          style: TextStyle(
                            fontSize: 18.sp,
                            color: const Color(0xFF11699C),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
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
