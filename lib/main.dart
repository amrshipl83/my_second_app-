import 'package:flutter/material.dart';
import 'package:my_second_app/services/auth_service.dart';
import 'package:firebase_core/firebase_core.dart'; 
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart'; 

import 'package:my_second_app/constants/app_colors.dart'; // 👈 تم تحديث هذا الملف
import 'package:my_second_app/screens/store_screen.dart'; 
import 'package:my_second_app/screens/seller_screen.dart';
import 'package:my_second_app/screens/consumer_store_screen.dart';
import 'package:my_second_app/screens/login_screen.dart'; // ⭐️ تم إضافة استيراد شاشة تسجيل الدخول ⭐️


void main() async {                                             
  WidgetsFlutterBinding.ensureInitialized();           
  
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  
  runApp(const MyApp());                                
} 

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // ⭐️ تعريف الثيم النهاري (Light Theme) ⭐️
  ThemeData _buildLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: kPrimaryColor,
      scaffoldBackgroundColor: kLightBackgroundColor,
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green)
          .copyWith(secondary: kPrimaryColor, background: kLightBackgroundColor, surface: kLightSurfaceColor),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: kDarkColor),
        bodyMedium: TextStyle(color: kDarkColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: kLightSurfaceColor,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFDEE2E6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kPrimaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  // ⭐️ تعريف الثيم الليلي (Dark Theme) ⭐️
  ThemeData _buildDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: kDarkPrimaryColor,
      scaffoldBackgroundColor: kDarkBackgroundColor,
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green)
          .copyWith(secondary: kDarkPrimaryColor, background: kDarkBackgroundColor, surface: kDarkSurfaceColor, brightness: Brightness.dark),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white70),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: kDarkSurfaceColor,
        filled: true,
        hintStyle: const TextStyle(color: Colors.white54),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kDarkPrimaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: kDarkSurfaceColor,
        foregroundColor: kDarkPrimaryColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'متجرنا الإلكتروني',
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: ThemeMode.system, 
      
      // تهيئة الـ RTL
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: LoginScreen(), // 👈 استخدام الشاشة المستوردة
    );
  }
}
