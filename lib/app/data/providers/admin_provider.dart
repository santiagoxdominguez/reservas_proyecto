import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/env.dart';

class AdminProvider {
  Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// GET /api/admin/dashboard
  Future getDashboard({required String token}) async {
    try {
      final response = await http.get(
        Uri.parse('${Env.baseUrl}/admin/dashboard'),
        headers: _headers(token),
      );
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// GET /api/admin/users?search=...&rol_id=...
  Future getUsers({
    required String token,
    String? search,
    int? rolId,
  }) async {
    try {
      final params = <String, String>{
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (rolId != null) 'rol_id': rolId.toString(),
      };
      final uri = Uri.parse('${Env.baseUrl}/admin/users')
          .replace(queryParameters: params.isEmpty ? null : params);

      final response = await http.get(uri, headers: _headers(token));
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// PUT /api/admin/users/{id}/role
  Future updateUserRole({
    required String token,
    required int userId,
    required int rolId,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${Env.baseUrl}/admin/users/$userId/role'),
        headers: _headers(token),
        body: jsonEncode({'rol_id': rolId}),
      );
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// GET /api/admin/reservations?status=...
  Future getReservations({
    required String token,
    String? status,
  }) async {
    try {
      final params = <String, String>{
        if (status != null && status.isNotEmpty) 'status': status,
      };
      final uri = Uri.parse('${Env.baseUrl}/admin/reservations')
          .replace(queryParameters: params.isEmpty ? null : params);

      final response = await http.get(uri, headers: _headers(token));
      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }
}