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

  Future login() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    final response = await _authRepository.login(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
    isLoading.value = false;

    if (response.success) {
      Get.snackbar(
        'Bienvenido',
        response.message.isNotEmpty
            ? response.message
            : 'Inicio de sesión exitoso',
        snackPosition: SnackPosition.BOTTOM,
      );

      final rolId = response.data?.user.rolId;
      if (rolId == 2) {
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
      );
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}