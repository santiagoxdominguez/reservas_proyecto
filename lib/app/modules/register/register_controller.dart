import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../routes/app_routes.dart';

class RegisterController extends GetxController {
  final AuthRepository _authRepository;
  RegisterController(this._authRepository);

  final formKey = GlobalKey<FormState>();
  final nombresController = TextEditingController();
  final apellidosController = TextEditingController();
  final telefonoController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmationController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    final response = await _authRepository.register(
      nombres: nombresController.text.trim(),
      apellidos: apellidosController.text.trim(),
      telefono: telefonoController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      passwordConfirmation: passwordConfirmationController.text,
    );
    isLoading.value = false;

    if (response.success) {
      Get.snackbar('Cuenta creada', response.message);
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.snackbar(
        'Error',
        response.message.isNotEmpty ? response.message : 'Verifica tus datos',
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    }
  }

  @override
  void onClose() {
    nombresController.dispose();
    apellidosController.dispose();
    telefonoController.dispose();
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmationController.dispose();
    super.onClose();
  }
}