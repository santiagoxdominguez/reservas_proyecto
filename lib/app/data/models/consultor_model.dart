import '../../utils/env.dart';

class ConsultorModel {
  final int id;
  final String nombres;
  final String apellidos;
  final String email;
  final String telefono;
  final String? foto;
  final int? totalReservationsConfirmed;
  final String? totalRevenue;

  ConsultorModel({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.email,
    required this.telefono,
    this.foto,
    this.totalReservationsConfirmed,
    this.totalRevenue,
  });

  String get fullName => '$nombres $apellidos'.trim();

  factory ConsultorModel.fromJson(Map<String, dynamic> json) {
    return ConsultorModel(
      id: json['id'] ?? 0,
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      email: json['email'] ?? '',
      telefono: json['telefono'] ?? '',
      foto: Env.resolveImageUrl(json['foto']?.toString()),
      totalReservationsConfirmed: json['total_reservations_confirmed'] != null
          ? int.tryParse(json['total_reservations_confirmed'].toString())
          : null,
      totalRevenue: json['total_revenue']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombres': nombres,
      'apellidos': apellidos,
      'email': email,
      'telefono': telefono,
      'foto': foto,
      'total_reservations_confirmed': totalReservationsConfirmed,
      'total_revenue': totalRevenue,
    };
  }
}