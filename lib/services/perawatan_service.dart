import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../model/perawatan.dart';
import 'tanaman_service.dart';

class PerawatanService {
  static String get apiUrl => TanamanService.apiUrl;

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

  // READ - Mengambil seluruh jadwal perawatan
  static Future<List<Perawatan>> getPerawatan() async {
    try {
      final uri =
          Uri.parse(apiUrl).replace(queryParameters: {'modul': 'perawatan'});
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengambil data perawatan. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .map((item) => Perawatan.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (decoded is Map<String, dynamic>) {
        if (decoded['success'] == false) {
          throw Exception(
              decoded['message'] ?? 'Gagal mengambil data perawatan');
        }
        if (decoded['data'] is List) {
          final List<dynamic> data = decoded['data'];
          return data
              .map((item) => Perawatan.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }

      throw Exception('Format response tidak valid');
    } catch (e) {
      throw Exception('Gagal mengambil data perawatan: $e');
    }
  }

  // INSERT
  static Future<bool> insertPerawatan(Perawatan perawatan) async {
    try {
      final hasilResponse = await _postWithRedirect({
        'modul': 'perawatan',
        'action': 'insert',
        'id_tanaman': perawatan.idTanaman,
        'tanggal_perawatan': perawatan.tanggalPerawatan,
        'jenis_perawatan': perawatan.jenisPerawatan,
        'catatan': perawatan.catatan,
        'status': perawatan.status,
      });

      if (hasilResponse.statusCode != 200) {
        throw Exception(
          'Gagal menyimpan perawatan. HTTP ${hasilResponse.statusCode}',
        );
      }

      final dynamic hasil = jsonDecode(hasilResponse.body);
      if (hasil is Map<String, dynamic> && hasil['success'] != true) {
        throw Exception(hasil['message'] ?? 'Gagal menambahkan perawatan');
      }
      return true;
    } catch (e) {
      throw Exception('Insert perawatan gagal: $e');
    }
  }

  // UPDATE STATUS
  static Future<bool> updateStatusPerawatan(String idJadwal) async {
    try {
      final hasilResponse = await _postWithRedirect({
        'modul': 'perawatan',
        'action': 'update',
        'id_jadwal': idJadwal,
        'status': 'Selesai',
      });

      if (hasilResponse.statusCode != 200) {
        throw Exception(
          'Gagal update status. HTTP ${hasilResponse.statusCode}',
        );
      }

      final dynamic hasil = jsonDecode(hasilResponse.body);
      if (hasil is Map<String, dynamic> && hasil['success'] != true) {
        throw Exception(hasil['message'] ?? 'Gagal memperbarui status');
      }
      return true;
    } catch (e) {
      throw Exception('Update status perawatan gagal: $e');
    }
  }

  // DELETE
  static Future<bool> deletePerawatan(String idJadwal) async {
    try {
      final hasilResponse = await _postWithRedirect({
        'modul': 'perawatan',
        'action': 'delete',
        'id_jadwal': idJadwal,
      });

      if (hasilResponse.statusCode != 200) {
        throw Exception(
          'Gagal menghapus perawatan. HTTP ${hasilResponse.statusCode}',
        );
      }

      final dynamic hasil = jsonDecode(hasilResponse.body);
      if (hasil is Map<String, dynamic> && hasil['success'] != true) {
        throw Exception(hasil['message'] ?? 'Gagal menghapus perawatan');
      }
      return true;
    } catch (e) {
      throw Exception('Delete perawatan gagal: $e');
    }
  }
}

