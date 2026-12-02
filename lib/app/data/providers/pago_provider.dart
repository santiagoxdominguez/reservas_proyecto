import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../utils/env.dart';

class PagoProvider {
  Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// POST /api/paypal/create-order
  Future<dynamic> createOrder({
    required String token,
    required int consultantId,
    required String reservationDate,
    required List<dynamic> slots,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Env.baseUrl}/paypal/create-order'),
        headers: _headers(token: token),
        body: jsonEncode({
          'consultant_id': consultantId,
          'reservation_date': reservationDate,
          'slots': slots,
        }),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al crear la orden de PayPal: $e',
      };
    }
  }

  /// GET /api/paypal/capture-order?token=...
  Future<dynamic> captureOrder({required String paypalOrderId}) async {
    try {
      final uri = Uri.parse('${Env.baseUrl}/paypal/capture-order')
          .replace(queryParameters: {'token': paypalOrderId});

      final response = await http.get(
        uri,
        headers: _headers(),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al capturar el pago de PayPal: $e',
      };
    }
  }

  /// GET /api/paypal/cancel-order?token=...
  Future<dynamic> cancelOrder({required String paypalOrderId}) async {
    try {
      final uri = Uri.parse('${Env.baseUrl}/paypal/cancel-order')
          .replace(queryParameters: {'token': paypalOrderId});

      final response = await http.get(
        uri,
        headers: _headers(),
      );

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic>
          ? decoded
          : {'success': false, 'message': 'Respuesta inesperada del servidor'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al cancelar el pago de PayPal: $e',
      };
    }
  }
}