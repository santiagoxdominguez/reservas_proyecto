import '../../services/storage_service.dart';
import '../models/consultor_reservation_model.dart';
import '../models/pago_model.dart';
import '../models/user_model.dart';
import '../providers/cliente_provider.dart';

class ClienteRepository {
  final ClienteProvider _clienteProvider;
  final StorageService _storageService;

  ClienteRepository(this._clienteProvider, this._storageService);

  /// GET /api/my-reservations
  Future getMyReservations({
    String? status,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return [];

    final raw = await _clienteProvider.getMyReservations(
      token: token,
      status: status,
    );

    if (raw is Map && raw['success'] == true) {
      final data = raw['data'];
      final rawList = data is List
          ? data
          : (data is Map && data['data'] is List ? data['data'] as List : []);

      return rawList
          .map((item) => ConsultorReservationModel.fromJson(
                Map.from(item as Map),
              ))
          .toList();
    }
    return [];
  }

  /// PUT /api/reservations/{id}/cancel
  Future cancelReservation({
    required int reservationId,
    String? reason,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Sesión no válida'};
    }

    final raw = await _clienteProvider.cancelReservation(
      token: token,
      reservationId: reservationId,
      reason: reason,
    );

    return raw is Map
        ? Map.from(raw)
        : {'success': false, 'message': 'Error al cancelar la reserva'};
  }

  /// GET /api/my-payments
  Future getMyPayments() async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return [];

    final raw = await _clienteProvider.getMyPayments(token: token);
    if (raw is Map && raw['success'] == true) {
      final data = raw['data'];
      final rawList = data is List
          ? data
          : (data is Map && data['data'] is List ? data['data'] as List : []);

      return rawList
          .map((item) => PagoModel.fromJson(
                Map.from(item as Map),
              ))
          .toList();
    }
    return [];
  }

  /// GET /api/my-profile
  Future getMyProfile() async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final raw = await _clienteProvider.getMyProfile(token: token);
    if (raw is Map && raw['success'] == true && raw['data'] is Map) {
      return UserModel.fromJson(Map.from(raw['data']));
    }
    return null;
  }

  /// PUT /api/my-profile
  Future updateMyProfile({
    required String nombres,
    required String apellidos,
    required String telefono,
    required String email,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Sesión no válida'};
    }

    final raw = await _clienteProvider.updateMyProfile(
      token: token,
      nombres: nombres,
      apellidos: apellidos,
      telefono: telefono,
      email: email,
    );

    return raw is Map
        ? Map.from(raw)
        : {'success': false, 'message': 'Error al actualizar el perfil'};
  }

  /// POST /api/my-profile/photo
  Future uploadProfilePhoto(String filePath) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Sesión no válida'};
    }

    final raw = await _clienteProvider.uploadProfilePhoto(
      token: token,
      filePath: filePath,
    );

    return raw is Map
        ? Map.from(raw)
        : {'success': false, 'message': 'Error al subir la imagen'};
  }

  /// PUT /api/change-password
  Future changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Sesión no válida'};
    }

    final raw = await _clienteProvider.changePassword(
      token: token,
      currentPassword: currentPassword,
      newPassword: newPassword,
      newPasswordConfirmation: newPasswordConfirmation,
    );

    return raw is Map
        ? Map.from(raw)
        : {'success': false, 'message': 'Error al cambiar la contraseña'};
  }
}