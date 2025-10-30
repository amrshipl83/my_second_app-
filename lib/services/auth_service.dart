import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ⭐️ دالة تسجيل الدخول بالبريد وكلمة المرور (تمت إضافتها) ⭐️
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        print('Firebase Auth Error: ${e.code} - ${e.message}');
      }
      // إرجاع null للسماح لشاشة Login بمعالجة الخطأ
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('General Error during sign in: $e');
      }
      return null;
    }
  }


  // تسجيل الدخول المجهول (مستخدم للتجار/العملاء غير المسجلين)
  Future<User?> signInAnonymously() async {
    try {
      final UserCredential userCredential = await _auth.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      if (kDebugMode) {
        print('Error signing in anonymously: $e');
      }
      return null;
    }
  }

  // دالة تسجيل الخروج
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      if (kDebugMode) {
        print('Error signing out: $e');
      }
    }
  }

  // تيار لمراقبة حالة المصادقة
  Stream<User?> get user => _auth.authStateChanges();
}
