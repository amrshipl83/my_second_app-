import 'package:flutter/material.dart';
import 'package:my_second_app/constants/app_colors.dart';
import 'package:my_second_app/services/auth_service.dart';
import 'package:my_second_app/screens/seller_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ⚠️ ويدجت شاشة تسجيل الدخول ⚠️
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  String? _errorMessage;

  // ⭐️ دالة محاولة تسجيل الدخول ⭐️
  void _loginTapped() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // ⭐️ تم تعديل الاستدعاء ليتوافق مع اسم الدالة الجديدة في AuthService ⭐️
      final User? user = await _authService.signInWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      setState(() {
        _isLoading = false;
      });

      if (user != null) {
        // التحقق من نوع المستخدم إذا لزم الأمر، لكن حالياً نوجه الجميع للبائع
        // هنا يمكن التحقق من دور المستخدم (بائع/مشتري)
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const SellerScreen()),
        );
      } else {
        // رسالة خطأ عامة أو محددة
        setState(() {
          _errorMessage = 'خطأ في اسم المستخدم أو كلمة المرور. حاول مجدداً.';
        });
      }
    }
  }

  // ⭐️ دالة تسجيل الدخول كزائر/مشتري (مجهول) ⭐️
  void _signInAsGuest() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final User? user = await _authService.signInAnonymously();

    setState(() {
      _isLoading = false;
    });

    if (user != null) {
      // توجيه الزائر إلى شاشة المشتري (سنبنيها لاحقاً)
      // حالياً، سنوجهه إلى شاشة البائع كـ Placeholder
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const SellerScreen()),
      );
    } else {
       setState(() {
          _errorMessage = 'فشل تسجيل الدخول كزائر. حاول مجدداً.';
        });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      // يتم حذف الـ AppBar في شاشات تسجيل الدخول عادةً
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400), // تحديد عرض النموذج للويب/سطح المكتب
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // الشعار
                Icon(Icons.category_rounded, size: 80, color: primaryColor),
                const SizedBox(height: 10),
                Text(
                  'أكسب - منصة تجار الجملة',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'سجل الدخول لحساب البائع الخاص بك',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 40),

                // رسالة الخطأ
                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: kDangerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: kDangerColor),
                    ),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: kDangerColor, fontWeight: FontWeight.bold),
                    ),
                  ),

                // نموذج تسجيل الدخول
                Form(
                  key: _formKey,
                  child: Column(
                    children: <Widget>[
                      // حقل البريد الإلكتروني
                      TextFormField(
                        controller: _emailController,
                        textAlign: TextAlign.right,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال البريد الإلكتروني.';
                          }
                          // التحقق الأساسي من تنسيق البريد
                          if (!RegExp(r'\b[\w\.-]+@[\w\.-]+\.\w{2,4}\b').hasMatch(value)) {
                            return 'الرجاء إدخال بريد إلكتروني صحيح.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // حقل كلمة المرور
                      TextFormField(
                        controller: _passwordController,
                        textAlign: TextAlign.right,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: Icon(Icons.lock_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال كلمة المرور.';
                          }
                          if (value.length < 6) {
                            return 'كلمة المرور يجب أن لا تقل عن 6 أحرف.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),

                      // زر تسجيل الدخول
                      ElevatedButton(
                        onPressed: _isLoading ? null : _loginTapped,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                            : const Text(
                                'تسجيل الدخول',
                                style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                      ),
                      const SizedBox(height: 20),

                      // زر تسجيل الدخول كزائر
                      TextButton(
                        onPressed: _isLoading ? null : _signInAsGuest,
                        child: Text(
                          'متابعة كزائر (تسجيل دخول مجهول)',
                          style: TextStyle(color: primaryColor.withOpacity(0.7), fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
