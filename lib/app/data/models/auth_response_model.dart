import 'user_model.dart';

class AuthResponseModel {
  final bool success;
  final String message;
  final AuthDataModel? data;
  final Map<String, dynamic>? errors;

  AuthResponseModel({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      success: json['success'] == true,
      message: json['message'] ?? '',
      data: json['data'] != null ? AuthDataModel.fromJson(json['data']) : null,
      errors: json['errors'] is Map<String, dynamic> ? json['errors'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data!.toJson(),
      if (errors != null) 'errors': errors,
    };
  }
}

class AuthDataModel {
  final UserModel user;
  final String token;
  final String tokenType;

  AuthDataModel({
    required this.user,
    required this.token,
    required this.tokenType,
  });

  /// Devuelve el encabezado listo para usar en peticiones protegidas: "Bearer <token>"
  String get authorizationHeader => '$tokenType $token'.trim();

  factory AuthDataModel.fromJson(Map<String, dynamic> json) {
    return AuthDataModel(
      user: UserModel.fromJson(json['user'] ?? {}),
      token: json['token'] ?? '',
      tokenType: json['token_type'] ?? 'Bearer',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'token': token,
      'token_type': tokenType,
    };
  }
}