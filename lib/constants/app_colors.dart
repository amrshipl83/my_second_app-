import 'package:flutter/material.dart';

// ===================================
// الثوابت والألوان الأساسية
// ===================================

// الألوان المستخدمة في الوضع النهاري (Light Theme)
const Color kPrimaryColor = Color(0xFF43B97F); 
const Color kDarkColor = Color(0xFF343A40);

// ⭐️ لون الخطر (Danger Color) للإشعارات - مطابق لتصميم HTML ⭐️
const Color kDangerColor = Color(0xFFDC3545); 

// ألوان مخصصة لخلفيات الضوء
const Color kLightBackgroundColor = Color(0xFFF5F7FA);
const Color kLightSurfaceColor = Colors.white; 

// ألوان مخصصة للـ Dark Mode
const Color kDarkBackgroundColor = Color(0xFF121212); // خلفية سوداء داكنة
const Color kDarkSurfaceColor = Color(0xFF1E1E1E); // أسطح داكنة
const Color kDarkPrimaryColor = Color(0xFF75DBA8); // لون أساسي مضيء للوضع الداكن

// تعريف التدرجات اللونية (Gradients)
const LinearGradient kBannerGradient = LinearGradient(
  colors: [Color(0xFF2D9E68), Color(0xFF43B97F)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const LinearGradient kBodyGradient = LinearGradient(
  colors: [Color(0xFFF5F7FA), Color(0xFFC3CFE2)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
