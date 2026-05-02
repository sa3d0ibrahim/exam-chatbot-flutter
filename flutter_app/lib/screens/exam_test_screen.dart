import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../constants.dart';

class ExamTestScreen extends StatefulWidget {
  final String examId;
  const ExamTestScreen({super.key, required this.examId});

  @override
  State<ExamTestScreen> createState() => _ExamTestScreenState();
}

class _ExamTestScreenState extends State<ExamTestScreen> {
  Map<String, dynamic>? _exam;
  bool _isLoading = true;
  List<String?> _answers = [];
  bool _submitted = false;
  Map<String, dynamic>? _results;

  @override
  void initState() {
    super.initState();
    _loadExam();
  }

  Future<void> _loadExam() async {
    try {
      final result = await ApiService.getExam(widget.examId);
      final exam = result['exam'];
      setState(() {
        _exam = exam;
        _answers = List.filled(
            (exam['questions'] as List).length, null);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitExam() async {
    if (_answers.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('من فضلك أجب على كل الأسئلة')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final result = await ApiService.submitExam(
          widget.examId, _answers.cast<String>());
      setState(() {
        _results = result;
        _submitted = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_exam?['title'] ?? 'الامتحان'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _submitted
              ? _buildResults()
              : _buildQuestions(),
    );
  }

  Widget _buildQuestions() {
    final questions = _exam?['questions'] as List? ?? [];
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            itemBuilder: (context, index) =>
                _buildQuestion(questions[index], index),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _submitExam,
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(AppConstants.primaryColor),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('تسليم الامتحان',
                style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestion(Map<String, dynamic> question, int index) {
    final options = (question['options'] as List?)?.cast<String>() ?? [];
    return Card(
      color: Color(AppConstants.cardColor),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('السؤال ${index + 1}',
                style: TextStyle(
                    color: Color(AppConstants.primaryColor),
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(question['question'] ?? '',
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ...options.map((option) => RadioListTile<String>(
                  value: option,
                  groupValue: _answers[index],
                  onChanged: (value) =>
                      setState(() => _answers[index] = value),
                  title: Text(option),
                  activeColor: Color(AppConstants.primaryColor),
                  contentPadding: EdgeInsets.zero,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final percentage = _results?['percentage'] ?? 0;
    final score = _results?['score'] ?? 0;
    final total = _results?['total'] ?? 0;
    final results = (_results?['results'] as List?) ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            color: Color(AppConstants.cardColor),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Text(
                    '$percentage%',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: percentage >= 50
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  Text('$score من $total سؤال صح',
                      style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  Text(
                    percentage >= 70
                        ? 'ممتاز! 🎉'
                        : percentage >= 50
                            ? 'كويس 👍'
                            : 'حاول تاني 💪',
                    style: const TextStyle(fontSize: 20),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...results.map((r) => _buildResultItem(r)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(AppConstants.primaryColor),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('رجوع للامتحانات',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(Map<String, dynamic> result) {
    final isCorrect = result['isCorrect'] == true;
    return Card(
      color: isCorrect
          ? Colors.green.withOpacity(0.1)
          : Colors.red.withOpacity(0.1),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(
          isCorrect ? Icons.check_circle : Icons.cancel,
          color: isCorrect ? Colors.green : Colors.red,
        ),
        title: Text(result['question'] ?? ''),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إجابتك: ${result['userAnswer']}',
                style: TextStyle(
                    color: isCorrect ? Colors.green : Colors.red)),
            if (!isCorrect)
              Text('الصح: ${result['correctAnswer']}',
                  style: const TextStyle(color: Colors.green)),
          ],
        ),
      ),
    );
  }
}
