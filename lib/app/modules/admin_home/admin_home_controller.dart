import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/consultor_reservation_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/admin_repository.dart';

class AdminHomeController extends GetxController {
  final AdminRepository _adminRepository;
  AdminHomeController(this._adminRepository);

  final currentIndex = 0.obs;

  // Tab 0: Resumen y Reservas
  final isLoadingDashboard = false.obs;
  final metrics = <String, dynamic>{}.obs;
  final reservations = <ConsultorReservationModel>[].obs;
  final selectedStatus = ''.obs; // '', 'confirmada', 'cancelada'

  // Tab 1: Usuarios y Roles
  final isLoadingUsers = false.obs;
  final users = <UserModel>[].obs;
  final searchController = TextEditingController();
  final selectedRoleFilter = RxnInt(); // null, 1, 2, 3

  @override
  void onInit() {
    super.onInit();
    loadOverview();
    fetchUsers();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }

  Future loadOverview() async {
    isLoadingDashboard.value = true;
    final dash = await _adminRepository.getDashboard();
    if (dash != null) {
      metrics.assignAll(dash);
    }
    final list = await _adminRepository.getReservations(
      status: selectedStatus.value.isEmpty ? null : selectedStatus.value,
    );
    reservations.assignAll(list);
    isLoadingDashboard.value = false;
  }

  Future filterReservations(String status) async {
    selectedStatus.value = status;
    await loadOverview();
  }

  Future fetchUsers() async {
    isLoadingUsers.value = true;
    final list = await _adminRepository.getUsers(
      search: searchController.text,
      rolId: selectedRoleFilter.value,
    );
    users.assignAll(list);
    isLoadingUsers.value = false;
  }

  Future filterUsersByRole(int? rolId) async {
    selectedRoleFilter.value = rolId;
    await fetchUsers();
  }

  String roleLabel(int rolId) {
    switch (rolId) {
      case 1:
        return 'Administrador';
      case 2:
        return 'Consultor';
      default:
        return 'Cliente';
    }
  }

  Color roleColor(int rolId) {
    switch (rolId) {
      case 1:
        return Colors.deepPurple;
      case 2:
        return Colors.indigo;
      default:
        return Colors.teal;
    }
  }

  Future changeUserRole(UserModel targetUser, int newRolId) async {
    if (targetUser.rolId == newRolId) return;

    final res = await _adminRepository.updateUserRole(
      userId: targetUser.id,
      rolId: newRolId,
    );

    if (res['success'] == true) {
      Get.snackbar(
        'Rol actualizado',
        '${targetUser.fullName} ahora es ${roleLabel(newRolId)}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
      await fetchUsers();
      await loadOverview();
    } else {
      Get.snackbar(
        'No se pudo actualizar',
        res['message']?.toString() ?? 'Error al cambiar el rol',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    }
  }
}