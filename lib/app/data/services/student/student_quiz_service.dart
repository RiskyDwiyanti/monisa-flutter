import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:monisa/app/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudentQuizService {
  static const String baseUrl = '${ApiConfig.baseUrl}';

  Future<String?> _token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Map<String, dynamic> _parse(http.Response response, String fallback) {
    final data = jsonDecode(response.body);

    return {
      'statusCode': response.statusCode,
      'success': data['success'] == true,
      'message': data['message'] ?? fallback,
      'data': data['data'],
      'errors': data['errors'],
    };
  }

  Map<String, dynamic> _failure(Object e) => {
        'statusCode': 0,
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
        'error': e.toString(),
      };

  Future<Map<String, String>> _jsonHeaders() async => {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await _token()}',
    };

  // Detail kuis
  Future<Map<String, dynamic>> getQuizDetail({
    required int classId,
    required int quizId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/student/classes/$classId/quizzes/$quizId'),
        headers: await _jsonHeaders(),
      );
      return _parse(response, 'Gagal memuat detail kuis.');
    } catch (e) {
      return _failure(e);
    }
  }

  // Mulai kuis (atau lanjutkan kalau masih berlangsung)
  Future<Map<String, dynamic>> startQuiz({
    required int classId,
    required int quizId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/student/classes/$classId/quizzes/$quizId/start'),
        headers: await _jsonHeaders(),
      );
      return _parse(response, 'Gagal memulai kuis.');
    } catch (e) {
      return _failure(e);
    }
  }

  // Kumpulkan jawaban
  Future<Map<String, dynamic>> submitQuiz({
    required int classId,
    required int quizId,
    required List<Map<String, dynamic>> answers,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/student/classes/$classId/quizzes/$quizId/submit'),
        headers: await _jsonHeaders(),
        body: jsonEncode({'answers': answers}),
      );
      return _parse(response, 'Gagal mengumpulkan kuis.');
    } catch (e) {
      return _failure(e);
    }
  }
  
}