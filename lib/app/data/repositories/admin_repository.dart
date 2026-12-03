import '../../services/storage_service.dart';
import '../models/consultor_reservation_model.dart';
import '../models/user_model.dart';
import '../providers/admin_provider.dart';

class AdminRepository {
  final AdminProvider _adminProvider;
  final StorageService _storageService;

  AdminRepository(this._adminProvider, this._storageService);

  Future getDashboard() async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final raw = await _adminProvider.getDashboard(token: token);
    if (raw is Map && raw['success'] == true && raw['data'] is Map) {
      return Map<String, dynamic>.from(raw['data']);
    }
    return null;
  }

  Future<List<UserModel>> getUsers({String? search, int? rolId}) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return [];

    final raw = await _adminProvider.getUsers(
      token: token,
      search: search,
      rolId: rolId,
    );

    if (raw is Map && raw['success'] == true && raw['data'] is List) {
      return (raw['data'] as List)
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return [];
  }

  Future updateUserRole({
    required int userId,
    required int rolId,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) {
      return {'success': false, 'message': 'Sesión no válida'};
    }

    final raw = await _adminProvider.updateUserRole(
      token: token,
      userId: userId,
      rolId: rolId,
    );

    return raw is Map
        ? Map<String, dynamic>.from(raw)
        : {'success': false, 'message': 'Error al actualizar rol'};
  }

  Future<List<ConsultorReservationModel>> getReservations(
      {String? status}) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return [];

    final raw = await _adminProvider.getReservations(
      token: token,
      status: status,
    );

    if (raw is Map && raw['success'] == true && raw['data'] is List) {
      return (raw['data'] as List)
          .map((e) => ConsultorReservationModel.fromJson(
              Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return [];
  }
}