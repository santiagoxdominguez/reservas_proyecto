import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../routes/app_routes.dart';

class MyPerfilController extends GetxController {
  final ClienteRepository _clienteRepository;
  final AuthRepository _authRepository;

  MyPerfilController(this._clienteRepository, this._authRepository);

  final user = Rxn<UserModel>();
  final isLoading = true.obs;
  final isSavingProfile = false.obs;
  final isUploadingPhoto = false.obs;
  final isChangingPassword = false.obs;

  final profileFormKey = GlobalKey<FormState>();
  final nombresController = TextEditingController();
  final apellidosController = TextEditingController();
  final telefonoController = TextEditingController();
  final emailController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  @override
  void onClose() {
    nombresController.dispose();
    apellidosController.dispose();
    telefonoController.dispose();
    emailController.dispose();
    super.onClose();
  }

  Future fetchProfile() async {
    isLoading.value = true;
    final data = await _clienteRepository.getMyProfile();
    if (data != null) {
      final userId = data.id.toString();
      final publicUrl = Supabase.instance.client.storage
          .from('perfiles')
          .getPublicUrl('user_$userId.jpg');

      final json = data.toJson();
      if (json['foto'] == null || !json['foto'].toString().startsWith('http')) {
        json['foto'] = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
      }
      user.value = UserModel.fromJson(json);

      nombresController.text = user.value!.nombres;
      apellidosController.text = user.value!.apellidos;
      telefonoController.text = user.value!.telefono;
      emailController.text = user.value!.email;
    }
    isLoading.value = false;
  }

  String _extractErrorMessage(Map res, String fallback) {
    if (res['errors'] is Map) {
      final errors = res['errors'] as Map;
      if (errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) {
          return first.first.toString();
        }
      }
    }
    return res['message']?.toString() ?? fallback;
  }

  /// Seleccionar foto de galería y subirla a Supabase Storage
  Future pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );

    if (picked == null) return;

    isUploadingPhoto.value = true;
    try {
      final userId = user.value?.id.toString() ?? 'default';
      final path = 'user_$userId.jpg';
      final file = File(picked.path);

      // 1. Subir archivo al bucket público 'perfiles' en Supabase Storage
      await Supabase.instance.client.storage
          .from('perfiles')
          .upload(
            path,
            file,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      // 2. Obtener URL pública y añadir timestamp para refrescar caché del avatar
      final basePublicUrl = Supabase.instance.client.storage
          .from('perfiles')
          .getPublicUrl(path);
      final downloadUrl =
          '$basePublicUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      // 3. Actualizar la vista inmediatamente con la nueva foto en la nube
      if (user.value != null) {
        final updatedJson = user.value!.toJson();
        updatedJson['foto'] = downloadUrl;
        user.value = UserModel.fromJson(updatedJson);
      }

      Get.snackbar(
        'Foto actualizada en la nube',
        'Tu foto de perfil se subió correctamente a Supabase Storage.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error al subir foto',
        'No se pudo subir la imagen a Supabase: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  /// PUT /api/my-profile
  Future saveProfile() async {
    if (!(profileFormKey.currentState?.validate() ?? false)) return;

    isSavingProfile.value = true;
    final res = await _clienteRepository.updateMyProfile(
      nombres: nombresController.text.trim(),
      apellidos: apellidosController.text.trim(),
      telefono: telefonoController.text.trim(),
      email: emailController.text.trim(),
    );
    isSavingProfile.value = false;

    if (res is Map && res['success'] == true) {
      await fetchProfile();
      Get.snackbar(
        'Perfil actualizado',
        res['message']?.toString() ?? 'Tus datos se guardaron correctamente.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Error al actualizar',
        res is Map
            ? _extractErrorMessage(res, 'No se pudo actualizar el perfil.')
            : 'No se pudo actualizar el perfil.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    }
  }

  /// Diálogo para PUT /api/change-password
  Future openChangePasswordDialog() async {
    final formKey = GlobalKey<FormState>();
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    final obscureCurrent = true.obs;
    final obscureNew = true.obs;

    await Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Cambiar contraseña'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentPassCtrl,
                    obscureText: obscureCurrent.value,
                    decoration: InputDecoration(
                      labelText: 'Contraseña actual',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(obscureCurrent.value
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () =>
                            obscureCurrent.value = !obscureCurrent.value,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Ingresa tu contraseña actual'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: newPassCtrl,
                    obscureText: obscureNew.value,
                    decoration: InputDecoration(
                      labelText: 'Nueva contraseña',
                      prefixIcon: const Icon(Icons.vpn_key_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(obscureNew.value
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => obscureNew.value = !obscureNew.value,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.length < 6) {
                        return 'Mínimo 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: confirmPassCtrl,
                    obscureText: obscureNew.value,
                    decoration: InputDecoration(
                      labelText: 'Confirmar nueva contraseña',
                      prefixIcon: const Icon(Icons.check_circle_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) {
                      if (v != newPassCtrl.text) {
                        return 'Las contraseñas no coinciden';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              Get.back();
            },
            child: const Text('Cancelar'),
          ),
          Obx(
            () => ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              onPressed: isChangingPassword.value
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;

                      FocusManager.instance.primaryFocus?.unfocus();
                      isChangingPassword.value = true;
                      final res = await _clienteRepository.changePassword(
                        currentPassword: currentPassCtrl.text,
                        newPassword: newPassCtrl.text,
                        newPasswordConfirmation: confirmPassCtrl.text,
                      );
                      isChangingPassword.value = false;

                      if (res is Map && res['success'] == true) {
                        Get.back();
                        Get.snackbar(
                          'Contraseña actualizada',
                          res['message']?.toString() ??
                              'Tu contraseña se cambió con éxito.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.green.shade700,
                          colorText: Colors.white,
                        );
                      } else {
                        Get.snackbar(
                          'Error',
                          res is Map
                              ? _extractErrorMessage(
                                  res, 'No se pudo cambiar la contraseña.')
                              : 'No se pudo cambiar la contraseña.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red.shade600,
                          colorText: Colors.white,
                        );
                      }
                    },
              child: isChangingPassword.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Actualizar'),
            ),
          ),
        ],
      ),
    );

    await Future.delayed(const Duration(milliseconds: 350));
    currentPassCtrl.dispose();
    newPassCtrl.dispose();
    confirmPassCtrl.dispose();
  }

  Future logout() async {
    await _authRepository.logout();
    Get.offAllNamed(AppRoutes.login);
  }
}