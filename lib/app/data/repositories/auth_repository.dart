import '../../services/storage_service.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';

class AuthRepository {
  final AuthProvider _authProvider;
  final StorageService _storageService;

  AuthRepository(this._authProvider, this._storageService);

  /// Inicia sesión, mapea la respuesta y guarda token + usuario si fue exitoso
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final raw = await _authProvider.login(
      email: email,
      password: password,
    );

    final authResponse = AuthResponseModel.fromJson(
      raw is Map<String, dynamic> ? raw : <String, dynamic>{},
    );

    if (authResponse.success && authResponse.data != null) {
      await _storageService.saveSession(
        token: authResponse.data!.token,
        user: authResponse.data!.user,
      );
    }

    return authResponse;
  }

  /// Registra un nuevo cliente, mapea la respuesta y guarda la sesión si fue exitoso
  Future<AuthResponseModel> register({
    required String nombres,
    required String apellidos,
    required String telefono,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final raw = await _authProvider.register(
      nombres: nombres,
      apellidos: apellidos,
      telefono: telefono,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    final authResponse = AuthResponseModel.fromJson(
      raw is Map<String, dynamic> ? raw : <String, dynamic>{},
    );

    if (authResponse.success && authResponse.data != null) {
      await _storageService.saveSession(
        token: authResponse.data!.token,
        user: authResponse.data!.user,
      );
    }

    return authResponse;
  }

  /// Cierra sesión en el servidor (revocando token) y limpia el almacenamiento local
  Future<bool> logout() async {
    final token = await _storageService.getToken();
    if (token != null && token.isNotEmpty) {
      await _authProvider.logout(token: token);
    }
    await _storageService.clearSession();
    return true;
  }

  /// Helpers rápidos para consultar el estado de la sesión desde cualquier controlador
  Future<bool> isLoggedIn() => _storageService.hasSession();

  Future<UserModel?> getCurrentUser() => _storageService.getUser();

  Future<String?> getToken() => _storageService.getToken();
}