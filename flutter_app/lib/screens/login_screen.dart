import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../constants.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showSnackBar('من فضلك اكمل البيانات');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final result = await AuthService.login(
          _emailController.text.trim(), _passwordController.text);
      if (result['token'] != null) {
        if (mounted) Navigator.pushReplacementNamed(context, '/chat');
      } else {
        _showSnackBar(result['error'] ?? 'خطأ في تسجيل الدخول');
      }
    } catch (e) {
      _showSnackBar('حدث خطأ: $e');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _googleLogin() async {
    setState(() => _isLoading = true);
    try {
      final result = await AuthService.signInWithGoogle();
      if (result['token'] != null) {
        if (mounted) Navigator.pushReplacementNamed(context, '/chat');
      }
    } catch (e) {
      _showSnackBar('حدث خطأ: $e');
    }
    setState(() => _isLoading = false);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 60),
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Color(AppConstants.primaryColor),
                      Color(AppConstants.secondaryColor),
                    ]),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(Icons.school_rounded,
                      size: 45, color: Colors.white),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('مرحباً بك',
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text('سجّل دخولك للمتابعة',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.6), fontSize: 16)),
              ),
              const SizedBox(height: 48),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration('البريد الإلكتروني', Icons.email_outlined),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _inputDecoration('كلمة المرور', Icons.lock_outline).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(AppConstants.primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('تسجيل الدخول',
                        style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _googleLogin,
                icon: const Icon(Icons.g_mobiledata, size: 24),
                label: const Text('الدخول بـ Google'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: Color(AppConstants.primaryColor)),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('مش عندك حساب؟ '),
                  TextButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: Text('سجّل دلوقتي',
                        style:
                            TextStyle(color: Color(AppConstants.primaryColor))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Color(AppConstants.surfaceColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(AppConstants.primaryColor)),
      ),
    );
  }
}
