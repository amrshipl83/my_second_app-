import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart'; // نحتاجها للـ debugPrint

// ==========================================================
// الثوابت (Constants) - نفس البيانات الموجودة في كود الـ JS
// ==========================================================
const String kNotificationApiEndpoint = "https://5uex7vzy64.execute-api.us-east-1.amazonaws.com/V2/new_nofiction";
// هذا المفتاح لا يجب أن يكون في الكود الفعلي، ولكننا نضعه مؤقتاً هنا للتحويل
const String kVapidKey = 'BM80NEJOqE5GfMHiU2AeJnzOo2DkorB5_VZEB8lSsjhrN8vrCLol2EYDaQOXsEDHG8Lon_72OMAW2W3cWuio0Bs';

class AuthService {
  // تعريف الـ Instances (بديل لـ const auth = getAuth(app);)
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // هيكل بيانات المستخدم (بديل لـ userDataToStore في JS)
  Map<String, dynamic> _createUserDataStore(User user, Map<String, dynamic>? firestoreData) {
    final String userRole = firestoreData?['role'] ?? 'buyer';
    
    return {
      'id': user.uid,
      'role': userRole,
      'fullname': firestoreData?['fullname'],
      'address': firestoreData?['address'],
      'merchantName': userRole == 'seller' ? (firestoreData?['merchantName'] ?? 'بائع') : null,
      'location': firestoreData?['location'],
    };
  }

  // منطق الحصول على بيانات المستخدم والدور (Firestore)
  Future<Map<String, dynamic>?> _getUserDataFromFirestore(String email) async {
    final List<String> collections = ['users', 'sellers', 'consumers'];
    
    for (String colName in collections) {
      final snapshot = await _db.collection(colName) // البحث في المجموعات (مثل deliverySupermarkets)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data();
      }
    }
    return null; 
  }

  // منطق تسجيل رمز FCM والـ API
  Future<void> _handleFCMRegistration(User user, String userRole, String userAddress) async {
    try {
      // الحصول على الرمز (Token) - (يعادل requestFCMToken في JS)
      String? fcmToken = await _fcm.getToken(vapidKey: kVapidKey);
      
      if (fcmToken != null) {
        // إرسال الرمز إلى الـ API - (يعادل registerFcmEndpoint في JS)
        final apiData = {
          'userId': user.uid,
          'fcmToken': fcmToken,
          'role': userRole,
          'address': userAddress,
        };

        await http.post(
          Uri.parse(kNotificationApiEndpoint),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(apiData),
        );
      }
    } catch (e) {
      debugPrint('Error during FCM registration: $e');
    }
  }
  
  // دالة تسجيل الدخول الرئيسية
  Future<Map<String, dynamic>> signIn({
    required String email, 
    required String password
  }) async {
    if (email.isEmpty || password.isEmpty) {
      return {'success': false, 'message': 'يرجى ملء جميع الحقول المطلوبة.'};
    }
    
    try {
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      final User user = userCredential.user!;
      
      final Map<String, dynamic>? firestoreData = await _getUserDataFromFirestore(email);
      if (firestoreData == null) {
          return {'success': false, 'message': '❌ حدث خطأ داخلي: لم يتم العثور على بيانات المستخدم.'};
      }
      
      final String userRole = firestoreData['role'] ?? 'buyer';
      final String userAddress = firestoreData['address'] ?? '';
      
      await _handleFCMRegistration(user, userRole, userAddress);
      
      // تخزين البيانات محليًا (بديل localStorage)
      final userDataToStore = _createUserDataStore(user, firestoreData);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('loggedUser', jsonEncode(userDataToStore));
      
      return {
        'success': true, 
        'message': '✅ تم تسجيل الدخول بنجاح!',
        'role': userRole,
      };
      
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      if (e.code == 'user-not-found' || e.code == 'invalid-email') {
          errorMessage = '❌ البريد الإلكتروني غير مسجل.';
      } else if (e.code == 'wrong-password') {
          errorMessage = '❌ كلمة المرور غير صحيحة.';
      } else {
          errorMessage = '❌ حدث خطأ أثناء تسجيل الدخول. يرجى المحاولة مرة أخرى.';
      }
      return {'success': false, 'message': errorMessage};
      
    } catch (e) {
      return {'success': false, 'message': '❌ حدث خطأ غير متوقع: يرجى التحقق من اتصالك.'};
    }
  }
}
