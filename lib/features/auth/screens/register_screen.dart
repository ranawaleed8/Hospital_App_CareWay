import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:g_project/core/images.dart';
import 'package:g_project/features/auth/providers/auth_provider.dart';
import 'package:g_project/features/auth/screens/login_screen.dart';
import 'package:g_project/features/home/layout.dart';
import 'package:g_project/shared/services/toast_manager.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterState();
}

class _RegisterState extends ConsumerState<RegisterScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final dateController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();

  String gender = "male";
  bool passToggle = true;
  bool confirmPassToggle = true;
  final Map<String, String> genderMap = {"ذكر": "male", "أنثى": "female"};

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale("ar", "EG"),
    );
    if (picked != null) {
      setState(() {
        dateController.text = picked.toIso8601String().split("T")[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    ref.listen(authStateProvider, (previous, next) {
      next.whenOrNull(
        data: (data) {
          if (data == null) return;

          if (data.success) {
            // ✅ نجاح التسجيل
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("تم إنشاء الحساب بنجاح 🎉"),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeLayout()),
              (route) => false,
            );
          } else {
            // ❌ فشل (Validation Errors)
            if (data.errors != null && data.errors!.isNotEmpty) {
              data.errors!.forEach((key, value) {
                ToastManager.showError(value.join(", "));
              });
            } else {
              ToastManager.showError(data.message ?? "حدث خطأ غير متوقع");
            }
          }
        },
        error: (err, _) {
          ToastManager.showError(err.toString());
        },
      );
    });

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) {
        return Scaffold(
          body: Stack(
            children: [_buildBackground(), _buildFormContainer(authState)],
          ),
        );
      },
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.register),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildFormContainer(AsyncValue authState) {
    return Padding(
      padding: EdgeInsets.all(13.w).copyWith(top: 43.w, bottom: 25.w),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          color: Colors.white,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                const SizedBox(height: 30),
                _buildField(
                  nameController,
                  "الاسم بالكامل",
                  Icons.person,
                  isName: true,
                ),
                _buildGenderSelection(),
                _buildDateField(),
                _buildField(
                  phoneController,
                  "رقم الهاتف",
                  Icons.phone,
                  isPhone: true,
                ),
                _buildField(addressController, "العنوان", Icons.location_on),
                _buildField(
                  emailController,
                  "البريد الإلكتروني",
                  Icons.email,
                  isEmail: true,
                ),
                _buildPasswordField(
                  passController,
                  "كلمة المرور",
                  passToggle,
                  () => setState(() => passToggle = !passToggle),
                ),
                _buildPasswordField(
                  confirmPassController,
                  "تأكيد كلمة المرور",
                  confirmPassToggle,
                  () => setState(() => confirmPassToggle = !confirmPassToggle),
                  isConfirm: true,
                ),
                SizedBox(height: 20.h),
                authState.isLoading ? _buildLoading() : _buildSubmitButton(),
                const SizedBox(height: 15),
                _buildSignInRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool isEmail = false,
    bool isPhone = false,
    bool isName = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 320.w),
          child: TextFormField(
            controller: controller,
            keyboardType:
                isEmail
                    ? TextInputType.emailAddress
                    : isPhone
                    ? TextInputType.phone
                    : TextInputType.text,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "هذا الحقل مطلوب";
              }
              if (isName) {
                final words = value.trim().split(" ");
                if (words.length < 3)
                  return "الاسم يجب أن يتكون من 3 كلمات على الأقل";
              }
              if (isEmail && !value.contains('@')) {
                return "أدخل بريد إلكتروني صحيح";
              }
              if (isPhone && value.length < 10) {
                return "أدخل رقم هاتف صحيح";
              }
              return null;
            },
            style: TextStyle(color: const Color(0xFF1F2D3D), fontSize: 16.sp),
            decoration: _inputDecoration(hint, icon),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(
    TextEditingController controller,
    String hint,
    bool isObscured,
    VoidCallback toggle, {
    bool isConfirm = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 320.w),
          child: TextFormField(
            controller: controller,
            obscureText: isObscured,
            validator: (value) {
              if (value == null || value.isEmpty) return "أدخل $hint";
              if (value.length < 8)
                return "كلمة المرور يجب أن تكون 8 أحرف على الأقل";
              if (isConfirm && value != passController.text) {
                return "كلمتا المرور غير متطابقتين";
              }
              return null;
            },
            style: TextStyle(color: const Color(0xFF1F2D3D), fontSize: 16.sp),
            decoration: _inputDecoration(hint, Icons.lock).copyWith(
              suffixIcon: InkWell(
                onTap: toggle,
                child: Icon(
                  isObscured ? Icons.visibility_off : Icons.visibility,
                  color: const Color(0x943C5A6E),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 320.w),
          child: TextFormField(
            controller: dateController,
            readOnly: true,
            onTap: _selectDate,
            validator: (value) => value!.isEmpty ? "أدخل تاريخ الميلاد" : null,
            decoration: _inputDecoration("تاريخ الميلاد", Icons.date_range),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderSelection() {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 320.w),
          child: Row(
            children: [
              _buildRadioButton("ذكر"),
              SizedBox(width: 15.w),
              _buildRadioButton("أنثى"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRadioButton(String label) {
    return Row(
      children: [
        Radio<String>(
          value: label,
          groupValue:
              genderMap.entries
                  .firstWhere((entry) => entry.value == gender)
                  .key, // المفتاح اللي بيظهر
          onChanged: (val) {
            setState(() {
              gender = genderMap[val]!; // نخزن القيمة API
            });
          },
          activeColor: const Color(0xFF11699C),
        ),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
            color: const Color(0xFF11699C),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: () async {
        final fcmToken = await FirebaseMessaging.instance.getToken();
        if (formKey.currentState!.validate()) {
          final body = {
            "name": nameController.text.trim(),
            "email": emailController.text.trim(),
            "phone": phoneController.text.trim(),
            "address": addressController.text.trim(),
            "gender": gender,
            "date_of_birth": dateController.text.trim(),
            "password": passController.text.trim(),
            "password_confirmation": confirmPassController.text.trim(),
            "fcm_token": fcmToken ?? '',
          };
          await ref.read(authStateProvider.notifier).register(body);
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF11699C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
      ),
      child: Text(
        "إنشاء حساب",
        style: TextStyle(
          fontSize: 18.sp,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const CircularProgressIndicator(color: Color(0xFF11699C));
  }

  Widget _buildSignInRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "لديك حساب بالفعل؟ ",
          style: TextStyle(
            color: Color(0xA111699C),
            fontWeight: FontWeight.w500,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LoginScreen()),
            );
          },
          child: const Text(
            "تسجيل الدخول",
            style: TextStyle(
              color: Color(0xFFFF8C38),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      hintText: hint,
      hintStyle: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 15.sp,
        color: const Color(0x7A050D26),
      ),
      prefixIcon: Icon(icon, color: const Color(0xC811699C)),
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
        borderSide: const BorderSide(color: Color(0xC811699C), width: 2),
      ),
    );
  }
}
