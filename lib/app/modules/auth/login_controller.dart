import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthRepository _authRepository;
  LoginController(this._authRepository);

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login() async {
    if (isLoading.value) return;
    if (!formKey.currentState!.validate()) return;

    FocusManager.instance.primaryFocus?.unfocus();
    isLoading.value = true;

    try {
      final response = await _authRepository.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (response.success) {
        final user = response.data?.user;
        final nombre = user?.nombres ?? '';

        Get.snackbar(
          nombre.isNotEmpty ? '¡Hola, $nombre!' : 'Bienvenido',
          response.message.isNotEmpty
              ? response.message
              : 'Inicio de sesión exitoso',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );

        final rolId = user?.rolId;
        if (rolId == 1) {
          Get.offAllNamed(AppRoutes.adminHome);
        } else if (rolId == 2) {
          Get.offAllNamed(AppRoutes.consultantHome);
        } else {
          Get.offAllNamed(AppRoutes.home);
        }
      } else {
        Get.snackbar(
          'Error de acceso',
          response.message.isNotEmpty
              ? response.message
              : 'Credenciales incorrectas',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error de conexión',
        'No se pudo conectar con el servidor. Verifica tu red.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}