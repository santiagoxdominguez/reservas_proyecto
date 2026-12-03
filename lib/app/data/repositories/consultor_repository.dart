import '../../services/storage_service.dart';
import '../models/consultor_calendar_model.dart';
import '../models/consultor_model.dart';
import '../models/consultor_reservation_model.dart';
import '../models/paginated_consultor_response_model.dart';
import '../providers/consultor_provider.dart';

class ConsultorRepository {
  final ConsultorProvider _consultorProvider;
  final StorageService _storageService;

  ConsultorRepository(this._consultorProvider, this._storageService);

  /// Obtiene la lista paginada de consultores (soporta búsqueda opcional)
  Future<PaginatedConsultorResponseModel?> getConsultants({
    int page = 1,
    String? search,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final raw = await _consultorProvider.getConsultants(
      token: token,
      page: page,
      search: search,
    );

    if (raw is Map && raw['success'] == true) {
      return PaginatedConsultorResponseModel.fromJson(
          Map<String, dynamic>.from(raw));
    }
    return null;
  }

  /// Obtiene el detalle de un consultor específico por ID
  Future<ConsultorModel?> getConsultantById(int consultantId) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final raw = await _consultorProvider.getConsultantById(
      token: token,
      consultantId: consultantId,
    );

    if (raw is Map && raw['success'] == true && raw['data'] is Map) {
      return ConsultorModel.fromJson(Map<String, dynamic>.from(raw['data']));
    }
    return null;
  }

  /// Obtiene los horarios disponibles (09:00 - 18:00) de un consultor en una fecha YYYY-MM-DD
  Future<ConsultorCalendarModel?> getConsultantCalendar({
    required int consultantId,
    required String date,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final raw = await _consultorProvider.getConsultantCalendar(
      token: token,
      consultantId: consultantId,
      date: date,
    );

    if (raw is Map && raw['success'] == true && raw['data'] is Map) {
      return ConsultorCalendarModel.fromJson(
          Map<String, dynamic>.from(raw['data']));
    }
    return null;
  }

  /// Obtiene las reservas asignadas al consultor autenticado (para rol consultor)
  Future<List<ConsultorReservationModel>> getConsultantReservations({
    String? status,
  }) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return [];

    final raw = await _consultorProvider.getConsultantReservations(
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
              Map<String, dynamic>.from(item as Map)))
          .toList();
    }
    return [];
  }

  /// Obtiene la agenda del consultor autenticado en una fecha YYYY-MM-DD
  Future<ConsultorCalendarModel?> getMyCalendar({required String date}) async {
    final token = await _storageService.getToken();
    if (token == null || token.isEmpty) return null;

    final raw = await _consultorProvider.getMyCalendar(
      token: token,
      date: date,
    );

    if (raw is Map && raw['success'] == true && raw['data'] is Map) {
      return ConsultorCalendarModel.fromJson(
          Map<String, dynamic>.from(raw['data']));
    }
    return null;
  }
}