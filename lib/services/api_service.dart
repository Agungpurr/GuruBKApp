import 'dart:convert';
import 'package:bk_counseling_app/config/api_config.dart';
import 'package:bk_counseling_app/models/counseling_model.dart';
import 'package:bk_counseling_app/models/mbti_model.dart';
import 'package:bk_counseling_app/models/question_model.dart';
import 'package:bk_counseling_app/models/riasec_model.dart';
import 'package:bk_counseling_app/models/test_result_model.dart';
import 'package:bk_counseling_app/models/user_model.dart';
import 'package:bk_counseling_app/services/storage_service.dart';
import 'package:http/http.dart' as http;

class ApiService {
  final StorageService _storage = StorageService();

  // ===========================================================
  //                      HEADERS TOKEN
  // ===========================================================
  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ===========================================================
  //                          AUTH
  // ===========================================================
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _storage.saveToken(data['token']);
        await _storage.saveUser(UserModel.fromJson(data['user']));
        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(response.body);
        return {'success': false, 'message': error['error'] ?? 'Login gagal'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<void> logout() async {
    await _storage.clearAll();
  }

  // ===========================================================
  //                        QUESTIONS
  // ===========================================================
  Future<List<QuestionModel>> getQuestions({String? type}) async {
    try {
      final headers = await _getHeaders();

      final url = type != null
          ? '${ApiConfig.baseUrl}/questions?type=$type'
          : '${ApiConfig.baseUrl}/questions';

      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        final List data = decoded['data'] ?? [];
        return data.map((json) => QuestionModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      print('Error fetching questions: $e');
      return [];
    }
  }

  /// Get all questions, optionally filtered by type
  /// Add a new question
  Future<bool> addQuestion(QuestionModel question) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/questions'),
            headers: headers,
            body: jsonEncode({
              'type': question.type,
              'code': question.code,
              'question': question.question,
            }),
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        return decoded['success'] == true || decoded['data'] != null;
      }
      return false;
    } catch (e) {
      print('Error adding question: $e');
      return false;
    }
  }

  /// Update an existing question
  Future<bool> updateQuestion(int id, QuestionModel question) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/questions/$id'),
            headers: headers,
            body: jsonEncode({
              'type': question.type,
              'code': question.code,
              'question': question.question,
            }),
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded['success'] == true || decoded['data'] != null;
      }
      return false;
    } catch (e) {
      print('Error updating question: $e');
      return false;
    }
  }

  /// Delete a question
  Future<bool> deleteQuestion(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(
            Uri.parse('${ApiConfig.baseUrl}/questions/$id'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded['success'] == true || decoded['message'] != null;
      }
      return false;
    } catch (e) {
      print('Error deleting question: $e');
      return false;
    }
  }

  // ===========================================================
  //                           MBTI
  // ===========================================================
  Future<List<MBTIModel>> getMBTIData() async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/mbti'), headers: headers)
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => MBTIModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching MBTI data: $e');
      return [];
    }
  }

  Future<bool> addMBTI(MBTIModel mbti) async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/mbti'),
            headers: headers,
            body: jsonEncode(mbti.toJson()),
          )
          .timeout(ApiConfig.timeout);

      return response.statusCode == 201;
    } catch (e) {
      print('Error adding MBTI: $e');
      return false;
    }
  }

  Future<bool> updateMBTI(String code, MBTIModel mbti) async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/mbti/$code'),
            headers: headers,
            body: jsonEncode(mbti.toJson()),
          )
          .timeout(ApiConfig.timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating MBTI: $e');
      return false;
    }
  }

  Future<bool> deleteMBTI(String code) async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .delete(
            Uri.parse('${ApiConfig.baseUrl}/mbti/$code'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting MBTI: $e');
      return false;
    }
  }

  // ===========================================================
  //                          RIASEC
  // ===========================================================
  Future<List<RIASECModel>> getRIASECData() async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/riasec'), headers: headers)
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => RIASECModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching RIASEC data: $e');
      return [];
    }
  }

  // ===========================================================
  //                        COUNSELING
  // ===========================================================
  Future<List<CounselingModel>> getCounselingData() async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/counseling'), headers: headers)
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => CounselingModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching counseling data: $e');
      return [];
    }
  }

  // ===========================================================
  //                      TEST RESULTS
  // ===========================================================
  Future<bool> submitTestResult({
    required String mbtiResult,
    required String riasecResult,
    required List<String> counselingProblems,
    required Map<String, bool> mbtiAnswers,
    required Map<String, bool> riasecAnswers,
    required Map<String, bool> counselingAnswers,
  }) async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/test-results'),
            headers: headers,
            body: jsonEncode({
              'mbti_result': mbtiResult,
              'riasec_result': riasecResult,
              'counseling_problems': counselingProblems,
              'mbti_answers': mbtiAnswers,
              'riasec_answers': riasecAnswers,
              'counseling_answers': counselingAnswers,
            }),
          )
          .timeout(ApiConfig.timeout);

      return response.statusCode == 201;
    } catch (e) {
      print('Error submitting test result: $e');
      return false;
    }
  }

  Future<List<TestResultModel>> getMyTestResults() async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/test-results/my'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => TestResultModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching my test results: $e');
      return [];
    }
  }

  Future<List<TestResultModel>> getAllTestResults() async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/test-results'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => TestResultModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching all test results: $e');
      return [];
    }
  }

  Future<bool> deleteTestResult(int id) async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .delete(
            Uri.parse('${ApiConfig.baseUrl}/test-results/$id'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting test result: $e');
      return false;
    }
  }

  // ===========================================================
  //                             STATS
  // ===========================================================
  Future<Map<String, int>> getStats() async {
    try {
      final headers = await _getHeaders();

      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/stats'),
            headers: headers,
          )
          .timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'totalTests': data['totalTests'] ?? 0,
          'testsWithProblems': data['testsWithProblems'] ?? 0,
        };
      }

      return {'totalTests': 0, 'testsWithProblems': 0};
    } catch (e) {
      print('Error fetching stats: $e');
      return {'totalTests': 0, 'testsWithProblems': 0};
    }
  }
}
