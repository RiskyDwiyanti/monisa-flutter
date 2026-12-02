import 'dart:convert';

import 'package:monisa/app/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class NotificationService {
  static const String baseUrl = '${ApiConfig.baseUrl}';

  // Ambil token Sanctum dari SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Header untuk request JSON
  Future<Map<String, String>> _headers() async {
    final token = await _getToken();

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Daftar notifikasi (role: student | teacher | parent)
  Future<Map<String, dynamic>> getNotifications({
    required String role,
    int page = 1,
  }) async {
    try {
      final headers = await _headers();

      final response = await http.get(
        Uri.parse('$baseUrl/$role/notifications?page=$page'),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      return {
        'statusCode': response.statusCode,
        'success': data['success'] == true,
        'message': data['message'] ?? 'Gagal memuat notifikasi.',
        'data': data['data'],
        'meta': data['meta'],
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

  // Jumlah notifikasi belum dibaca
  Future<Map<String, dynamic>> getUnreadCount({required String role}) async {
    try {
      final headers = await _headers();

      final response = await http.get(
        Uri.parse('$baseUrl/$role/notifications/unread-count'),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      return {
        'statusCode': response.statusCode,
        'success': data['success'] == true,
        'message': data['message'] ?? 'Gagal memuat jumlah notifikasi.',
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

  // Tandai satu notifikasi sudah dibaca
  Future<Map<String, dynamic>> markAsRead({
    required String role,
    required String id,
  }) async {
    try {
      final headers = await _headers();

      final response = await http.post(
        Uri.parse('$baseUrl/$role/notifications/$id/read'),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      return {
        'statusCode': response.statusCode,
        'success': data['success'] == true,
        'message': data['message'] ?? 'Gagal menandai notifikasi.',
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

  // Tandai semua notifikasi sudah dibaca
  Future<Map<String, dynamic>> markAllAsRead({required String role}) async {
    try {
      final headers = await _headers();

      final response = await http.post(
        Uri.parse('$baseUrl/$role/notifications/read-all'),
        headers: headers,
      );

      final data = jsonDecode(response.body);

      return {
        'statusCode': response.statusCode,
        'success': data['success'] == true,
        'message': data['message'] ?? 'Gagal menandai semua notifikasi.',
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
}