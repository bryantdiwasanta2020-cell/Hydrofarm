import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../model/tanaman.dart';

class TanamanService {
  static const String apiUrl =
      "https://script.google.com/macros/s/AKfycbzINSkAZvThTsw3m7FZhrxsRwps1iIgBIWltcB8MLD4lWGeXJZB_yIApRhqJgAAH7dj/exec";

  static Future<http.Response> _postWithRedirect(
    Map<String, dynamic> payload,
  ) async {
    if (kIsWeb) {
      final query = payload.map((k, v) => MapEntry(k, v.toString()));
      final uri = Uri.parse(apiUrl).replace(queryParameters: query);
      return await http.get(uri);
    }

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {'Content-Type': 'text/plain; charset=utf-8'},
      body: jsonEncode(payload),
    );

    if (response.statusCode == 302) {
      final redirectUrl = response.headers['location'];
      if (redirectUrl == null) {
        throw Exception('URL redirect tidak ditemukan');
      }
      return await http.get(Uri.parse(redirectUrl));
    }

    return response;
  }

  // READ / GET DATA (Slide 8)
  static Future<List<Tanaman>> getTanaman() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final dynamic decoded = json.decode(response.body);

        if (decoded is List) {
          return decoded
              .map((data) => Tanaman.fromJson(data as Map<String, dynamic>))
              .toList();
        } else if (decoded is Map<String, dynamic> && decoded['data'] is List) {
          final List list = decoded['data'];
          return list
              .map((data) => Tanaman.fromJson(data as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception('Format response tidak valid');
        }
      } else {
        throw Exception(
            'Gagal memuat data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal mengambil data tanaman: $e');
    }
  }

  // INSERT DATA (Slide 12)
  static Future<void> insertTanaman(Tanaman tanaman) async {
    try {
      final response = await _postWithRedirect({
        'action': 'insert',
        'nama_tanaman': tanaman.namaTanaman,
        'jenis_tanaman': tanaman.jenisTanaman,
        'tanggal_tanam': tanaman.tanggalTanam,
        'umur_panen': tanaman.umurPanen,
        'status': tanaman.status,
      });

      if (response.statusCode != 200) {
        throw Exception('Gagal menyimpan tanaman. HTTP ${response.statusCode}');
      }

      final dynamic hasil = jsonDecode(response.body);
      if (hasil is Map<String, dynamic> && hasil['success'] == false) {
        throw Exception(hasil['message'] ?? 'Gagal menyimpan tanaman');
      }
    } catch (e) {
      throw Exception('Error Insert: $e');
    }
  }

  // UPDATE / EDIT DATA (Slide 17)
  static Future<void> updateTanaman(Tanaman tanaman) async {
    try {
      final response = await _postWithRedirect({
        'action': 'update',
        'id_tanaman': tanaman.idTanaman,
        'nama_tanaman': tanaman.namaTanaman,
        'jenis_tanaman': tanaman.jenisTanaman,
        'tanggal_tanam': tanaman.tanggalTanam,
        'umur_panen': tanaman.umurPanen,
        'status': tanaman.status,
      });

      if (response.statusCode != 200) {
        throw Exception(
            'Gagal memperbarui tanaman. HTTP ${response.statusCode}');
      }

      final dynamic hasil = jsonDecode(response.body);
      if (hasil is Map<String, dynamic> && hasil['success'] == false) {
        throw Exception(hasil['message'] ?? 'Gagal memperbarui tanaman');
      }
    } catch (e) {
      throw Exception('Error Update: $e');
    }
  }

  // DELETE DATA (Slide 23)
  static Future<void> deleteTanaman(String idTanaman) async {
    try {
      final response = await _postWithRedirect({
        'action': 'delete',
        'id_tanaman': idTanaman,
      });

      if (response.statusCode != 200) {
        throw Exception('Gagal menghapus tanaman. HTTP ${response.statusCode}');
      }

      final dynamic hasil = jsonDecode(response.body);
      if (hasil is Map<String, dynamic> && hasil['success'] == false) {
        throw Exception(hasil['message'] ?? 'Gagal menghapus tanaman');
      }
    } catch (e) {
      throw Exception('Error Delete: $e');
    }
  }
}
