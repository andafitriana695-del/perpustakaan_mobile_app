import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Wrapper tipis di atas `http` untuk memanggil REST API Laravel,
/// termasuk menyimpan & menyertakan token Sanctum secara otomatis.
class ApiService {
  ApiService._internal();

  static final ApiService instance = ApiService._internal();

  static const _tokenKey = 'auth_token';

  String? _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
  }

  String? get token => _token;

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = Uri.parse('${ApiConfig.baseUrl}$path');
    if (query == null || query.isEmpty) return base;
    return base.replace(
      queryParameters: {
        ...base.queryParameters,
        ...query.map((k, v) => MapEntry(k, v.toString())),
      },
    );
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final res = await http.get(_uri(path, query), headers: _headers);
    return _handle(res);
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    final res = await http.post(
      _uri(path),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(res);
  }

  Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    final res = await http.put(
      _uri(path),
      headers: _headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(res);
  }

  dynamic _handle(http.Response res) {
    final isJson = res.headers['content-type']?.contains('application/json') ?? false;

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (!isJson) {
        // Server merespons 200 tapi bukan JSON (mis. halaman tantangan
        // anti-bot dari hosting, redirect, atau maintenance page).
        // Anggap ini kegagalan, jangan diam-diam kembalikan null.
        throw ApiException(
          'Server tidak mengembalikan data yang valid (bukan JSON). '
          'Kemungkinan server sedang bermasalah atau diblokir proteksi hosting.',
          statusCode: res.statusCode,
        );
      }
      return res.body.isNotEmpty ? jsonDecode(res.body) : null;
    }

    final decoded = isJson && res.body.isNotEmpty ? jsonDecode(res.body) : null;

    String message = 'Terjadi kesalahan (${res.statusCode}).';
    if (decoded is Map<String, dynamic>) {
      if (decoded['message'] is String) {
        message = decoded['message'] as String;
      }
      if (decoded['errors'] is Map) {
        final errors = decoded['errors'] as Map;
        final first = errors.values.isNotEmpty ? errors.values.first : null;
        if (first is List && first.isNotEmpty) {
          message = first.first.toString();
        }
      }
    }

    throw ApiException(message, statusCode: res.statusCode);
  }
}
