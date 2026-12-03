import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/env.dart';

class ConsultorProvider {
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

  /// GET /api/consultants?page=1&search=...
  Future getConsultants({
    required String token,
    int page = 1,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      };

      final uri = Uri.parse('${Env.baseUrl}/consultants')
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: _headers(token: token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener consultores: $e',
      };
    }
  }

  /// GET /api/consultants/{id}
  Future getConsultantById({
    required String token,
    required int consultantId,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('${Env.baseUrl}/consultants/$consultantId'),
        headers: _headers(token: token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener el consultor: $e',
      };
    }
  }

  /// GET /api/consultants/{id}/calendar?date=YYYY-MM-DD
  Future getConsultantCalendar({
    required String token,
    required int consultantId,
    required String date,
  }) async {
    try {
      final uri = Uri.parse('${Env.baseUrl}/consultants/$consultantId/calendar')
          .replace(queryParameters: {'date': date});

      final response = await http.get(
        uri,
        headers: _headers(token: token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener el calendario: $e',
      };
    }
  }

  /// GET /api/consultant/reservations (para el panel del consultor)
  Future getConsultantReservations({
    required String token,
    String? status,
  }) async {
    try {
      final uri = Uri.parse('${Env.baseUrl}/consultant/reservations').replace(
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );

      final response = await http.get(
        uri,
        headers: _headers(token: token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener reservas del consultor: $e',
      };
    }
  }

  /// GET /api/consultant/calendar?date=YYYY-MM-DD (agenda del consultor logueado)
  Future getMyCalendar({
    required String token,
    required String date,
  }) async {
    try {
      final uri = Uri.parse('${Env.baseUrl}/consultant/calendar')
          .replace(queryParameters: {'date': date});

      final response = await http.get(
        uri,
        headers: _headers(token: token),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión al obtener tu agenda: $e',
      };
    }
  }
}