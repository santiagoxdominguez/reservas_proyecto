import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/env.dart';

class AuthProvider {
  Map<String, String> _headers({String? token}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// POST /api/register
  Future<dynamic> register({
    required String nombres,
    required String apellidos,
    required String telefono,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Env.baseUrl}/register'),
        headers: _headers(),
        body: jsonEncode({
          'nombres': nombres,
          'apellidos': apellidos,
          'telefono': telefono,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión con el servidor: $e',
      };
    }
  }

  /// POST /api/login
  Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Env.baseUrl}/login'),
        headers: _headers(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión con el servidor: $e',
      };
    }
  }

  /// POST /api/logout
  Future<dynamic> logout({required String token}) async {
    try {
      final response = await http.post(
        Uri.parse('${Env.baseUrl}/logout'),
        headers: _headers(token: token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al cerrar sesión: $e',
      };
    }
  }
}