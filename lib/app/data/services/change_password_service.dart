import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:monisa/app/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChangePasswordService {
  static const String baseUrl = ApiConfig.baseUrl;

  /// Ambil token Sanctum dari SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Header untuk request JSON
  Future<Map<String, String>> _headers({bool withAuth = false}) async {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (withAuth) {
      final token = await _getToken();
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// Ambil pesan error pertama dari `errors` (422) jika ada,
  /// kalau tidak pakai `message`.
  String _resolveMessage(Map<String, dynamic> data, String fallback) {
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
    }
    return data['message']?.toString() ?? fallback;
  }

  /// Request POST bersama untuk semua endpoint password.
  /// Tidak mencetak body request/response karena berisi OTP & password.
  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    bool withAuth = false,
    required String fallbackMessage,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: await _headers(withAuth: withAuth),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      Map<String, dynamic> data;
      try {
        data = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } catch (_) {
        data = {};
      }

      final success = data['success'] == true;

      return {
        'statusCode': response.statusCode,
        'success': success,
        'message': _resolveMessage(data, fallbackMessage),
        'errors': data['errors'],
        'reset_token': data['reset_token'],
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

  // Request OTP lupa password
  Future<Map<String, dynamic>> forgotPassword({required String email}) {
    return _post(
      '/password/forgot',
      {'email': email},
      fallbackMessage: 'Gagal mengirim OTP.',
    );
  }

  // Verifikasi OTP -> mengembalikan reset_token
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) {
    return _post(
      '/password/verify-otp',
      {'email': email, 'otp': otp},
      fallbackMessage: 'Verifikasi OTP gagal.',
    );
  }

  // Reset password (belum login, setelah OTP valid)
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String resetToken,
    required String password,
    required String passwordConfirmation,
  }) {
    return _post(
      '/password/reset',
      {
        'email': email,
        'reset_token': resetToken,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      fallbackMessage: 'Gagal mengubah password.',
    );
  }

  // Ubah password (sudah login, butuh token Sanctum)
  Future<Map<String, dynamic>> changePassword({
    required String password,
    required String passwordConfirmation,
  }) {
    return _post(
      '/password/change',
      {
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      withAuth: true,
      fallbackMessage: 'Gagal mengubah password.',
    );
  }
}