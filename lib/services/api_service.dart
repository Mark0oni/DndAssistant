import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000/api';

  // РЕГИСТРАЦИЯ
  static Future<Map<String, dynamic>> register({
    required String login,
    required String password,
    required String realName,
    required int age,
    required String experience,
    required String preferredRole,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'login': login,
        'password': password,
        'real_name': realName,
        'age': age,
        'experience': experience,
        'preferred_role': preferredRole,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Ошибка регистрации: ${response.body}');
    }

    return json.decode(response.body) as Map<String, dynamic>;
  }

  // ЛОГИН
  static Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'login': login,
        'password': password,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Ошибка входа: ${response.body}');
    }

    return json.decode(response.body) as Map<String, dynamic>;
  }
}
