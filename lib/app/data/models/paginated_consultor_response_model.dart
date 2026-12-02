import 'consultor_model.dart';

class PaginatedConsultorResponseModel {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final List<ConsultorModel> data;

  PaginatedConsultorResponseModel({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.data,
  });

  bool get hasMorePages => currentPage < lastPage;

  factory PaginatedConsultorResponseModel.fromJson(Map<String, dynamic> json) {
    final payload = json['data'] is Map<String, dynamic> ? json['data'] : json;
    final rawList = payload['data'] is List ? payload['data'] as List : [];

    return PaginatedConsultorResponseModel(
      currentPage: int.tryParse((payload['current_page'] ?? 1).toString()) ?? 1,
      lastPage: int.tryParse((payload['last_page'] ?? 1).toString()) ?? 1,
      perPage: int.tryParse((payload['per_page'] ?? 15).toString()) ?? 15,
      total: int.tryParse((payload['total'] ?? rawList.length).toString()) ?? 0,
      data: rawList
          .map((item) => ConsultorModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}