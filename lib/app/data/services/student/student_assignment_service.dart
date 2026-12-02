import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:monisa/app/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudentAssignmentService {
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

  // Detail tugas + status pengumpulan siswa
  Future<Map<String, dynamic>> getAssignmentDetail({
    required int classId,
    required int assignmentId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/student/classes/$classId/assignments/$assignmentId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer ${await _token()}',
        },
      );
      return _parse(response, 'Gagal memuat detail tugas.');
    } catch (e) {
      return _failure(e);
    }
  }

  // Kumpulkan jawaban (multipart, field "files[]")
  Future<Map<String, dynamic>> submitAssignment({
    required int classId,
    required int assignmentId,
    required List<XFile> files,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/student/classes/$classId/assignments/$assignmentId/submit'),
      );

      // Content-Type tidak diisi manual, supaya boundary multipart dibuat otomatis.
      request.headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer ${await _token()}',
      });

      for (final file in files) {
        final bytes = await file.readAsBytes(); // aman untuk Flutter web
        request.files.add(
          http.MultipartFile.fromBytes('files[]', bytes, filename: file.name),
        );
      }

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      return _parse(response, 'Gagal mengumpulkan tugas.');
    } catch (e) {
      return _failure(e);
    }
  }
}