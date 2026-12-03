import '../../utils/env.dart';

class UserModel {
  final int id;
  final String nombres;
  final String apellidos;
  final String email;
  final String telefono;
  final String? foto;
  final int? rolId;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.email,
    required this.telefono,
    this.foto,
    this.rolId,
    this.createdAt,
  });

  String get fullName => '$nombres $apellidos'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      email: json['email'] ?? '',
      telefono: json['telefono'] ?? '',
      foto: Env.resolveImageUrl(json['foto']?.toString()),
      rolId: json['rol_id'] != null ? int.tryParse(json['rol_id'].toString()) : null,
      createdAt: json['created_at']?.toString(),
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
      'rol_id': rolId,
      'created_at': createdAt,
    };
  }
}