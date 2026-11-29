import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'tanaman_service.dart';

class AuthService {
  static String get apiUrl => TanamanService.apiUrl;

  static const FlutterSecureStorage storage = FlutterSecureStorage();

  static Future<http.Response> _postWithRedirect(
    Map<String, dynamic> payload,
  ) async {
    if (kIsWeb) {
      final query = payload.map((k, v) => MapEntry(k, v.toString()));
      final uri = Uri.parse(apiUrl).replace(queryParameters: query);
      return await http.get(uri).timeout(const Duration(seconds: 30));
    }

    final response = await http
        .post(
          Uri.parse(apiUrl),
          headers: {'Content-Type': 'text/plain;charset=utf-8'},
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 302) {
      final redirectUrl = response.headers['location'];
      if (redirectUrl == null) {
        throw Exception('URL redirect tidak ditemukan');
      }
      return await http
          .get(Uri.parse(redirectUrl))
          .timeout(const Duration(seconds: 30));
    }

    return response;
  }

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _postWithRedirect({
        'modul': 'auth',
        'action': 'login',
        'username': username,
        'password': password,
      });

      if (response.statusCode != 200) {
        throw Exception('Server tidak dapat dihubungi');
      }

      final result = jsonDecode(response.body);

      if (result['success'] != true) {
        throw Exception(result['message'] ?? 'Login gagal');
      }

      // Simpan token secara aman
      await storage.write(key: 'auth_token', value: result['token']?.toString());

      // Simpan informasi pengguna
      await storage.write(key: 'user_data', value: jsonEncode(result['data']));

      return Map<String, dynamic>.from(result['data']);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Terjadi kesalahan koneksi: $e');
    }
  }

  // Mengambil token login
  static Future<String?> getToken() async {
    return await storage.read(key: 'auth_token');
  }

  // Mengambil data pengguna
  static Future<Map<String, dynamic>?> getUser() async {
    final data = await storage.read(key: 'user_data');
    if (data == null) return null;
    return Map<String, dynamic>.from(jsonDecode(data));
  }

  // Menghapus sesi lokal
  static Future<void> clearSession() async {
    await storage.delete(key: 'auth_token');
    await storage.delete(key: 'user_data');
  }

  // LOGOUT
  static Future<void> logout() async {
    try {
      final token = await getToken();
      if (token != null) {
        await _postWithRedirect({
          'modul': 'auth',
          'action': 'logout',
          'token': token,
        });
      }
    } finally {
      // Hapus sesi lokal meskipun request server gagal
      await clearSession();
    }
  }
}

