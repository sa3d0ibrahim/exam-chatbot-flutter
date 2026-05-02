import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../constants.dart';
import 'exam_test_screen.dart';
import 'subscription_screen.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  List<dynamic> _exams = [];
  bool _isLoading = true;
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await AuthService.getCurrentUser();
    setState(() => _isPremium = user?['subscription'] == 'premium');

    if (_isPremium) {
      try {
        final result = await ApiService.getExams();
        setState(() {
          _exams = result['exams'] ?? [];
          _isLoading = false;
        });
      } catch (e) {
        setState(() => _isLoading = false);
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الامتحانات'),
        centerTitle: true,
      ),
      body: !_isPremium
          ? _buildUpgradePrompt()
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _exams.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _exams.length,
                      itemBuilder: (context, index) =>
                          _buildExamCard(_exams[index]),
                    ),
    );
  }

  Widget _buildUpgradePrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline,
                size: 80, color: Color(AppConstants.primaryColor)),
            const SizedBox(height: 24),
            const Text('محتوى Premium',
                style:
                    TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'الامتحانات متاحة للمشتركين فقط\nاشترك الآن للوصول لكل الامتحانات',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.6), fontSize: 16),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SubscriptionScreen())),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(AppConstants.primaryColor),
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('اشترك الآن',
                  style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open,
              size: 64, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text('لا توجد امتحانات حالياً',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.4), fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildExamCard(Map<String, dynamic> exam) {
    return Card(
      color: Color(AppConstants.cardColor),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Color(AppConstants.primaryColor),
              Color(AppConstants.secondaryColor),
            ]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.quiz_outlined, color: Colors.white),
        ),
        title: Text(exam['title'] ?? 'امتحان',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(exam['subject'] ?? '',
            style: TextStyle(color: Colors.white.withOpacity(0.6))),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ExamTestScreen(examId: exam['id'])),
        ),
      ),
    );
  }
}
