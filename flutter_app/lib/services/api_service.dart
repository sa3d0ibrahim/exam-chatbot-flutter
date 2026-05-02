import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants.dart';

class ApiService {
  static const _storage = FlutterSecureStorage();

  static Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'token', value: token);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'token');
  }

  static Future<Map<String, String>> _headers({bool withToken = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (withToken) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // Auth
  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/register'),
      headers: await _headers(withToken: false),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/login'),
      headers: await _headers(withToken: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(res.body);
  }

  // نقطة نهاية جديدة آمنة للمصادقة بالبريد الإلكتروني باستخدام Firebase ID Token
  static Future<Map<String, dynamic>> emailLogin(String idToken) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/email-login'),
      headers: await _headers(withToken: false),
      body: jsonEncode({'idToken': idToken}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/google'),
      headers: await _headers(withToken: false),
      body: jsonEncode({'idToken': idToken}),
    );
    return jsonDecode(res.body);
  }

  // Chat
  static Future<Map<String, dynamic>> sendMessage(String message, String sessionId) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}/chat/message'),
      headers: await _headers(),
      body: jsonEncode({'message': message, 'sessionId': sessionId}),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> sendMessageWithFile(
      String message, String sessionId, File file) async {
    final token = await getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConstants.baseUrl}/chat/message-with-file'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['message'] = message;
    request.fields['sessionId'] = sessionId;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    final response = await request.send();
    final body = await response.stream.bytesToString();
    return jsonDecode(body);
  }

  static Future<Map<String, dynamic>> getChatHistory(String sessionId) async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}/chat/history/$sessionId'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getSessions() async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}/chat/sessions'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  // Exams
  static Future<Map<String, dynamic>> getExams() async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}/exams'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getExam(String examId) async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}/exams/$examId'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> submitExam(
      String examId, List<String> answers) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}/exams/$examId/submit'),
      headers: await _headers(),
      body: jsonEncode({'answers': answers}),
    );
    return jsonDecode(res.body);
  }

  // Subscription
  static Future<Map<String, dynamic>> getSubscriptionStatus() async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}/subscription/status'),
      headers: await _headers(),
    );
    return jsonDecode(res.body);
  }
}
