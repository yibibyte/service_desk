import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class Api {
  static String get base {
    const hostWin = '127.0.0' + '.1';
    const hostAndroid = '10.0.2' + '.2';
    const portAndPath = ':' + '8000/api';
    if (kIsWeb) return 'http://' + hostWin + portAndPath;
    return 'http://' + (Platform.isAndroid ? hostAndroid : hostWin) + portAndPath;
  }

  static String? token, userName, userRole;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  static void logout() => token = userName = userRole = null;

  static dynamic _decode(http.Response r) => jsonDecode(utf8.decode(r.bodyBytes));

  static Future<Map<String, dynamic>> login(String login, String password) async {
    final r = await http.post(Uri.parse('$base/auth/login'),
        headers: _headers, body: jsonEncode({'login': login, 'password': password}));
    if (r.statusCode != 200) throw Exception('Неверный логин или пароль');
    final data = _decode(r);
    token = data['access_token'];
    userName = data['full_name'];
    userRole = data['role'];
    return data;
  }

  static Future<Map<String, dynamic>> summary() async {
    final r = await http.get(Uri.parse('$base/reports/summary'), headers: _headers);
    if (r.statusCode != 200) throw Exception('Ошибка загрузки сводки');
    final d = _decode(r);
    return Map<String, dynamic>.from(d is List ? (d.isNotEmpty ? d.first : {}) : d);
  }

  static Future<List<dynamic>> equipment({String? status}) async {
    final uri = Uri.parse('$base/equipment/').replace(
        queryParameters: (status != null && status.isNotEmpty) ? {'status': status} : null);
    final r = await http.get(uri, headers: _headers);
    if (r.statusCode != 200) throw Exception('Ошибка загрузки оборудования');
    return _decode(r) as List;
  }

  static Future<List<dynamic>> requests() async {
    final r = await http.get(Uri.parse('$base/requests/'), headers: _headers);
    if (r.statusCode != 200) throw Exception('Ошибка загрузки заявок');
    return _decode(r) as List;
  }

  static Future<void> createRequest(Map<String, dynamic> body) async {
    final r = await http.post(Uri.parse('$base/requests/'),
        headers: _headers, body: jsonEncode(body));
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw Exception('Ошибка создания (${r.statusCode})');
    }
  }

  static Future<List<dynamic>> maintenance() async {
    final r = await http.get(Uri.parse('$base/maintenance/'), headers: _headers);
    if (r.statusCode != 200) throw Exception('Ошибка загрузки ТО');
    return _decode(r) as List;
  }
  static Future<void> completeMaintenance(int id) async {
    final r = await http.post(Uri.parse('$base/maintenance/$id/complete'), headers: _headers);
    if (r.statusCode != 200) {
      final body = _decode(r);
      final msg = (body is Map && body['detail'] != null)
          ? body['detail'].toString()
          : 'Ошибка отметки ТО (${r.statusCode})';
      throw Exception(msg);
    }
  }
}
