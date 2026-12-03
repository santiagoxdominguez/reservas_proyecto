import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/consultor_reservation_model.dart';
import '../../data/repositories/cliente_repository.dart';

class MyReservationController extends GetxController {
  final ClienteRepository _clienteRepository;

  MyReservationController(this._clienteRepository);

  final allReservations = <ConsultorReservationModel>[].obs;
  final isLoading = true.obs;
  final selectedFilter = 'todas'.obs; // 'todas', 'confirmada', 'pendiente', 'cancelada'

  List<ConsultorReservationModel> get filteredReservations {
    final filter = selectedFilter.value.toLowerCase();
    if (filter == 'todas') return allReservations;
    return allReservations
        .where((r) => r.reservationStatus.toLowerCase() == filter)
        .toList();
  }

  int countByStatus(String status) {
    if (status == 'todas') return allReservations.length;
    return allReservations
        .where((r) => r.reservationStatus.toLowerCase() == status)
        .length;
  }

  @override
  void onInit() {
    super.onInit();
    fetchReservations();
  }

  Future<void> fetchReservations() async {
    isLoading.value = true;
    final list = await _clienteRepository.getMyReservations();
    allReservations.assignAll(list);
    isLoading.value = false;
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<void> promptCancelReservation(
      ConsultorReservationModel reservation) async {
    final reasonController = TextEditingController();

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancelar reservación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Deseas cancelar tu cita del ${reservation.formattedDate} (${reservation.formattedStartTime} - ${reservation.formattedEndTime})?',
              style: const TextStyle(fontSize: 13.5),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Motivo (opcional)',
                hintText: 'Ej. Cambio de horario...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Volver'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    final reason = reasonController.text;
    reasonController.dispose();

    if (confirmed != true) return;

    final res = await _clienteRepository.cancelReservation(
      reservationId: reservation.id,
      reason: reason,
    );

    if (res['success'] == true) {
      Get.snackbar(
        'Cita cancelada',
        res['message']?.toString() ?? 'Tu reservación fue cancelada.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
      await fetchReservations();
    } else {
      Get.snackbar(
        'No se pudo cancelar',
        res['message']?.toString() ?? 'Intenta nuevamente.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    }
  }
}