import '../../services/storage_service.dart';
import '../providers/pago_provider.dart';

class PagoRepository {
  final PagoProvider _pagoProvider;
  final StorageService _storageService;

  PagoRepository(this._pagoProvider, this._storageService);

  Future<dynamic> createOrder({
    required int consultantId,
    required String reservationDate,
    required List<dynamic> slots,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      return {
        'success': false,
        'message': 'Sesión expirada. Inicia sesión nuevamente.',
      };
    }

    final raw = await _pagoProvider.createOrder(
      token: token,
      consultantId: consultantId,
      reservationDate: reservationDate,
      slots: slots,
    );

    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return {
      'success': false,
      'message': 'No se pudo iniciar el pago con PayPal',
    };
  }

  Future<dynamic> captureOrder(String paypalOrderId) async {
    final raw = await _pagoProvider.captureOrder(paypalOrderId: paypalOrderId);
    return raw is Map
        ? Map<String, dynamic>.from(raw)
        : {'success': false, 'message': 'Error al confirmar el pago'};
  }

  Future<dynamic> cancelOrder(String paypalOrderId) async {
    final raw = await _pagoProvider.cancelOrder(paypalOrderId: paypalOrderId);
    return raw is Map
        ? Map<String, dynamic>.from(raw)
        : {'success': false, 'message': 'Error al cancelar el pago'};
  }
}