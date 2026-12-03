import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/consultor_reservation_model.dart';
import 'myreservation_controller.dart';

class MyReservationView extends GetView<MyReservationController> {
  const MyReservationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Reservaciones'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchReservations,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtros por estado con contador y sin recorte visual
          Obx(() {
            final current = controller.selectedFilter.value;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  _filterChip(
                    'Todas (${controller.countByStatus('todas')})',
                    'todas',
                    current,
                  ),
                  const SizedBox(width: 8),
                  _filterChip(
                    'Confirmadas (${controller.countByStatus('confirmada')})',
                    'confirmada',
                    current,
                  ),
                  const SizedBox(width: 8),
                  _filterChip(
                    'Pendientes (${controller.countByStatus('pendiente')})',
                    'pendiente',
                    current,
                  ),
                  const SizedBox(width: 8),
                  _filterChip(
                    'Canceladas (${controller.countByStatus('cancelada')})',
                    'cancelada',
                    current,
                  ),
                ],
              ),
            );
          }),

          // Lista de reservaciones filtradas
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final items = controller.filteredReservations;

              if (items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.fetchReservations,
                  child: ListView(
                    children: [
                      const SizedBox(height: 120),
                      Icon(Icons.event_busy,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'No tienes reservaciones en esta categoría',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.fetchReservations,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _ReservationCard(
                      reservation: item,
                      onCancel: () => controller.promptCancelReservation(item),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value, String current) {
    final selected = current == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: Colors.indigo,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
      ),
      onSelected: (_) => controller.setFilter(value),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ConsultorReservationModel reservation;
  final VoidCallback onCancel;

  const _ReservationCard({
    required this.reservation,
    required this.onCancel,
  });

  Color _statusColor() {
    switch (reservation.reservationStatus.toLowerCase()) {
      case 'confirmada':
        return Colors.green.shade700;
      case 'cancelada':
        return Colors.red.shade700;
      default:
        return Colors.orange.shade800;
    }
  }

  @override
  Widget build(BuildContext context) {
    final consultantName = reservation.consultant?.fullName ??
        'Consultor #${reservation.consultantId}';
    final statusColor = _statusColor();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.indigo.shade50,
                  child: const Icon(Icons.person, color: Colors.indigo),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consultantName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Cita #${reservation.id}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    reservation.reservationStatus.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 16, color: Colors.grey.shade700),
                const SizedBox(width: 6),
                Text(
                  reservation.formattedDate,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey.shade700),
                const SizedBox(width: 6),
                Text(
                  '${reservation.formattedStartTime} - ${reservation.formattedEndTime}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: \$${reservation.totalPrice.toStringAsFixed(2)} USD',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                    fontSize: 14,
                  ),
                ),
                if (!reservation.isCancelled)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade600,
                    ),
                    onPressed: onCancel,
                    icon: const Icon(Icons.cancel_outlined, size: 18),
                    label: const Text('Cancelar cita'),
                  ),
              ],
            ),
            if (reservation.cancellationReason != null &&
                reservation.cancellationReason!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Motivo: ${reservation.cancellationReason}',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: Colors.red.shade700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}