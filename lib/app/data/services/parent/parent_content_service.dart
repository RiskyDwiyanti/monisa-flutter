import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:monisa/app/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ParentContentService {
  static const String baseUrl = '${ApiConfig.baseUrl}';

  Future<String?> _token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, dynamic>> _get(String path, String fallbackMessage) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$path'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${await _token()}',
        },
      );
      final data = jsonDecode(response.body);

      return {
        'statusCode': response.statusCode,
        'success': data['success'] == true,
        'message': data['message'] ?? fallbackMessage,
        'data': data['data'],
        'errors': data['errors'],
      };
    } catch (e) {
      return {
        'statusCode': 0,
        'success': false,
        'message': 'Tidak dapat terhubung ke server.',
        'error': e.toString(),
      };
    }
  }

  // Daftar tugas & kuis anak dari akun orang tua yang login
  Future<Map<String, dynamic>> getContents() =>
      _get('parent/contents', 'Gagal memuat daftar tugas.');

  // Detail tugas biasa + pengumpulan anak
  Future<Map<String, dynamic>> getAssignmentDetail({
    required int studentId,
    required int assignmentId,
  }) =>
      _get('parent/children/$studentId/assignments/$assignmentId',
          'Gagal memuat detail tugas.');

  // Detail kuis + jawaban anak
  Future<Map<String, dynamic>> getQuizDetail({
    required int studentId,
    required int classId,
    required int quizId,
  }) =>
      _get('parent/children/$studentId/classes/$classId/quizzes/$quizId',
          'Gagal memuat detail kuis.');
}