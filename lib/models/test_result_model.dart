class TestResultModel {
  final int id;
  final int studentId;
  final String studentName;
  final String mbtiResult;
  final String riasecResult;
  final List<String> counselingProblems;
  final Map<String, bool> mbtiAnswers;
  final Map<String, bool> riasecAnswers;
  final Map<String, bool> counselingAnswers;
  final DateTime testDate;

  TestResultModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.mbtiResult,
    required this.riasecResult,
    required this.counselingProblems,
    required this.mbtiAnswers,
    required this.riasecAnswers,
    required this.counselingAnswers,
    required this.testDate,
  });

  factory TestResultModel.fromJson(Map<String, dynamic> json) {
    return TestResultModel(
      id: json['id'],
      studentId: json['student_id'],
      studentName: json['student_name'] ?? '',
      mbtiResult: json['mbti_result'],
      riasecResult: json['riasec_result'],
      counselingProblems: json['counseling_problems'] != null
          ? List<String>.from(json['counseling_problems'] is String
              ? (json['counseling_problems'] as String)
                  .replaceAll('[', '')
                  .replaceAll(']', '')
                  .replaceAll('"', '')
                  .split(',')
                  .map((e) => e.trim())
              : json['counseling_problems'])
          : [],
      mbtiAnswers: Map<String, bool>.from(
          json['mbti_answers'] is String ? {} : json['mbti_answers'] ?? {}),
      riasecAnswers: Map<String, bool>.from(
          json['riasec_answers'] is String ? {} : json['riasec_answers'] ?? {}),
      counselingAnswers: Map<String, bool>.from(
          json['counseling_answers'] is String
              ? {}
              : json['counseling_answers'] ?? {}),
      testDate: DateTime.parse(json['test_date']),
    );
  }
}
