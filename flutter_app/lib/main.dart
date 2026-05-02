import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/auth_service.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/exams_screen.dart';
import 'screens/subscription_screen.dart';
import 'constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exam Chatbot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: Color(AppConstants.primaryColor),
          secondary: Color(AppConstants.secondaryColor),
          background: Color(AppConstants.backgroundColor),
          surface: Color(AppConstants.surfaceColor),
        ),
        scaffoldBackgroundColor: Color(AppConstants.backgroundColor),
        fontFamily: 'Cairo',
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/chat': (context) => const ChatScreen(),
        '/exams': (context) => const ExamsScreen(),
        '/subscription': (context) => const SubscriptionScreen(),
      },
    );
  }
}
