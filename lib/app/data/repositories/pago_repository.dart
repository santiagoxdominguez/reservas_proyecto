import '../../services/storage_service.dart';
import '../models/pago_model.dart';
import '../providers/pago_provider.dart';

class PagoRepository {
  final PagoProvider _pagoProvider;
  final StorageService _storageService;

  PagoRepository(this._pagoProvider, this._storageService);

  Future<PayPalOrderModel?> createOrder({
    required int consultantId,
    required String reservationDate,
    required List slots,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final raw = await _pagoProvider.createOrder(
      token: token,
      consultantId: consultantId,
      reservationDate: reservationDate,
      slots: slots,
    );

    if (raw is Map && raw['success'] == true && raw['data'] is Map) {
      return PayPalOrderModel.fromJson(
        Map<String, dynamic>.from(raw['data']),
      );
    }
    return null;
  }

  Future captureOrder(String paypalOrderId) async {
    final raw = await _pagoProvider.captureOrder(paypalOrderId: paypalOrderId);
    return raw is Map
        ? Map<String, dynamic>.from(raw)
        : {'success': false, 'message': 'Error al confirmar el pago'};
  }

  Future cancelOrder(String paypalOrderId) async {
    final raw = await _pagoProvider.cancelOrder(paypalOrderId: paypalOrderId);
    return raw is Map
        ? Map<String, dynamic>.from(raw)
        : {'success': false, 'message': 'Error al cancelar el pago'};
  }
}