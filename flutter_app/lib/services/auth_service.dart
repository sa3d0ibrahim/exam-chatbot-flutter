import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'api_service.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _googleSignIn = GoogleSignIn();

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr == null) return null;
    return jsonDecode(userStr);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user));
  }

  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final result = await ApiService.register(name, email, password);
    if (result['token'] != null) {
      await ApiService.saveToken(result['token']);
      await saveUser(result['user']);
    }
    return result;
  }

  // تحديث طريقة تسجيل الدخول لاستخدام Firebase Client SDK للتحقق من البريد والكلمة
  // ثم إرسال idToken إلى الـ Backend
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      // الخطوة 1: التحقق من البريد الإلكتروني وكلمة المرور باستخدام Firebase Client SDK
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // الخطوة 2: الحصول على idToken من Firebase
      final idToken = await userCredential.user?.getIdToken();
      if (idToken == null) {
        throw Exception('Failed to get ID token');
      }

      // الخطوة 3: إرسال idToken إلى الـ Backend للحصول على JWT الخاص بنا
      final result = await ApiService.emailLogin(idToken);

      if (result['token'] != null) {
        await ApiService.saveToken(result['token']);
        await saveUser(result['user']);
      }
      return result;
    } catch (e) {
      // إعادة تعيين حالة Firebase Auth إذا فشل الاتصال بالـ Backend
      await _auth.signOut();
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google sign in cancelled');

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    await _auth.signInWithCredential(credential);
    final result = await ApiService.googleLogin(googleAuth.idToken!);

    if (result['token'] != null) {
      await ApiService.saveToken(result['token']);
      await saveUser(result['user']);
    }
    return result;
  }

  static Future<void> logout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    await ApiService.deleteToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  static Future<bool> isLoggedIn() async {
    final token = await ApiService.getToken();
    return token != null;
  }
}
