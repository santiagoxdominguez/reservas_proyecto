import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/env.dart';

class ClienteProvider {
  Map<String, String> _headers(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// GET /api/my-reservations?status=...
  Future<dynamic> getMyReservations({
    required String token,
    String? status,
  }) async {
    try {
      final uri = Uri.parse('${Env.baseUrl}/my-reservations').replace(
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );

      final response = await http.get(
        uri,
        headers: _headers(token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener tus reservas: $e',
      };
    }
  }

  /// PUT /api/reservations/{id}/cancel
  Future<dynamic> cancelReservation({
    required String token,
    required int reservationId,
    String? reason,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${Env.baseUrl}/reservations/$reservationId/cancel'),
        headers: _headers(token),
        body: jsonEncode({
          if (reason != null && reason.trim().isNotEmpty)
            'cancellation_reason': reason.trim(),
        }),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al cancelar la reserva: $e',
      };
    }
  }

  /// GET /api/my-payments
  Future<dynamic> getMyPayments({required String token}) async {
    try {
      final response = await http.get(
        Uri.parse('${Env.baseUrl}/my-payments'),
        headers: _headers(token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener tus pagos: $e',
      };
    }
  }

  /// GET /api/my-profile
  Future<dynamic> getMyProfile({required String token}) async {
    try {
      final response = await http.get(
        Uri.parse('${Env.baseUrl}/my-profile'),
        headers: _headers(token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener el perfil: $e',
      };
    }
  }

  /// PUT /api/my-profile
  Future<dynamic> updateMyProfile({
    required String token,
    required String nombres,
    required String apellidos,
    required String telefono,
    required String email,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${Env.baseUrl}/my-profile'),
        headers: _headers(token),
        body: jsonEncode({
          'nombres': nombres,
          'apellidos': apellidos,
          'telefono': telefono,
          'email': email,
        }),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al actualizar perfil: $e',
      };
    }
  }

  /// POST /api/my-profile/photo (multipart/form-data)
  Future<dynamic> uploadProfilePhoto({
    required String token,
    required String filePath,
  }) async {
    try {
      final uri = Uri.parse('${Env.baseUrl}/my-profile/photo');
      final request = http.MultipartRequest('POST', uri)
        ..headers['Accept'] = 'application/json'
        ..headers['Authorization'] = 'Bearer $token'
        ..files.add(await http.MultipartFile.fromPath('foto', filePath));

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      final decoded = jsonDecode(response.body);

      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al subir la foto: $e',
      };
    }
  }

  /// PUT /api/change-password
  Future<dynamic> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('${Env.baseUrl}/change-password'),
        headers: _headers(token),
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPasswordConfirmation,
        }),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al cambiar contraseña: $e',
      };
    }
  }
}