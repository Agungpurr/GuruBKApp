import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/question_model.dart';
import '../../services/api_service.dart';
import '../../utils/backward_chaining.dart';
import 'test_result_page.dart';

class ComprehensiveTestPage extends StatefulWidget {
  final UserModel user;
  const ComprehensiveTestPage({Key? key, required this.user}) : super(key: key);

  @override
  State<ComprehensiveTestPage> createState() => _ComprehensiveTestPageState();
}

class _ComprehensiveTestPageState extends State<ComprehensiveTestPage> {
  final _apiService = ApiService();

  int currentQuestion = 0;
  Map<String, bool> mbtiAnswers = {};
  Map<String, bool> riasecAnswers = {};
  Map<String, bool> counselingAnswers = {};

  List<QuestionModel> allQuestions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      setState(() => _isLoading = true);

      // Load all questions from API with explicit type filter
      final mbtiQuestions = await _apiService.getQuestions(type: 'mbti');
      final riasecQuestions = await _apiService.getQuestions(type: 'riasec');
      final counselingQuestions =
          await _apiService.getQuestions(type: 'counseling');

      print('📊 Loaded Questions:');
      print('  MBTI: ${mbtiQuestions.length}');
      print('  RIASEC: ${riasecQuestions.length}');
      print('  Counseling: ${counselingQuestions.length}');

      setState(() {
        allQuestions = [
          ...mbtiQuestions,
          ...riasecQuestions,
          ...counselingQuestions,
        ];
        _isLoading = false;
      });

      if (allQuestions.isEmpty) {
        _showSnackBar('Tidak ada soal tersedia. Hubungi admin.');
      } else {
        print('✅ Total questions loaded: ${allQuestions.length}');
      }
    } catch (e) {
      print('❌ Error loading questions: $e');
      setState(() => _isLoading = false);
      _showSnackBar('Error loading questions: $e');
    }
  }

  void _answerQuestion(bool answer) {
    if (currentQuestion >= allQuestions.length) return;

    final question = allQuestions[currentQuestion];
    // Normalize type to lowercase for consistency
    String type = question.type.toLowerCase();
    String code = question.code;

    setState(() {
      if (type == 'mbti') {
        mbtiAnswers[code] = answer;
      } else if (type == 'riasec') {
        riasecAnswers[code] = answer;
      } else if (type == 'counseling') {
        counselingAnswers[code] = answer;
      }

      if (currentQuestion < allQuestions.length - 1) {
        currentQuestion++;
      } else {
        _calculateAndShowResults();
      }
    });
  }

  Future<void> _calculateAndShowResults() async {
    try {
      setState(() => _isLoading = true);

      print('🔍 Calculating results...');
      print('  MBTI Answers: ${mbtiAnswers.length}');
      print('  RIASEC Answers: ${riasecAnswers.length}');
      print('  Counseling Answers: ${counselingAnswers.length}');

      // Backward Chaining calculations
      final mbtiResult = BackwardChaining.calculateMBTI(mbtiAnswers);
      final riasecResult = BackwardChaining.calculateRIASEC(riasecAnswers);
      final counselingProblems =
          BackwardChaining.calculateCounseling(counselingAnswers);

      print('📊 Results:');
      print('  MBTI: ${mbtiResult['type']}');
      print('  RIASEC: ${riasecResult['type']}');
      print('  Counseling Problems: ${counselingProblems.length}');

      // Submit to API
      final success = await _apiService.submitTestResult(
        mbtiResult: mbtiResult['type'],
        riasecResult: riasecResult['type'],
        counselingProblems: counselingProblems,
        mbtiAnswers: mbtiAnswers,
        riasecAnswers: riasecAnswers,
        counselingAnswers: counselingAnswers,
      );

      setState(() => _isLoading = false);

      if (!mounted) return;

      if (success) {
        print('✅ Test results submitted successfully');
        // Navigate to result page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TestResultPage(
              user: widget.user,
              mbtiResult: mbtiResult['type'],
              riasecResult: riasecResult['type'],
              counselingProblems: counselingProblems,
            ),
          ),
        );
      } else {
        _showSnackBar('Gagal menyimpan hasil tes. Coba lagi.');
      }
    } catch (e) {
      print('❌ Error calculating results: $e');
      setState(() => _isLoading = false);
      _showSnackBar('Error: $e');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Get section color based on type
  Color _getSectionColor(String type) {
    switch (type.toLowerCase()) {
      case 'mbti':
        return Colors.purple;
      case 'riasec':
        return Colors.green;
      case 'counseling':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  // Get section name
  String _getSectionName(String type) {
    switch (type.toLowerCase()) {
      case 'mbti':
        return 'MBTI';
      case 'riasec':
        return 'RIASEC';
      case 'counseling':
        return 'Konseling';
      default:
        return type.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF6366F1),
          title: const Text('Loading...'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (allQuestions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF6366F1),
          title: const Text('Error'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              const Text('Tidak ada soal tersedia'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    final question = allQuestions[currentQuestion];
    double progress = (currentQuestion + 1) / allQuestions.length;
    String sectionName = _getSectionName(question.type);
    Color sectionColor = _getSectionColor(question.type);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: sectionColor,
        title: Text('Tes $sectionName'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(sectionColor),
              minHeight: 8,
            ),
            const SizedBox(height: 10),
            Text(
              'Pertanyaan ${currentQuestion + 1} dari ${allQuestions.length}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: sectionColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: sectionColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: sectionColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      question.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Bagian: $sectionName',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: sectionColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              question.question,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Column(
                children: [
                  _buildAnswerButton('Ya / Setuju', true, Colors.green),
                  const SizedBox(height: 15),
                  _buildAnswerButton('Tidak / Tidak Setuju', false, Colors.red),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerButton(String text, bool value, Color color) {
    return InkWell(
      onTap: () => _answerQuestion(value),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 5,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: Center(
                child: Icon(
                  value ? Icons.check : Icons.close,
                  color: color,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
