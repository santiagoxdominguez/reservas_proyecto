import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'reservation_controller.dart';

class ReservationView extends GetView<ReservationController> {
  const ReservationView({super.key});

  void _openCheckoutSummarySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Obx(() {
          final count = controller.selectedSlots.length;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Resumen de tu reservación',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _summaryLine('Consultor', controller.consultor.fullName),
                        const Divider(height: 18),
                        _summaryLine('Fecha', controller.readableDate),
                        const Divider(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              count > 1
                                  ? 'Horarios ($count citas)'
                                  : 'Horario (1 cita)',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: controller.selectedSlots
                                  .map(
                                    (s) => Padding(
                                      padding: const EdgeInsets.only(bottom: 3),
                                      child: Text(
                                        s.timeRange,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        _summaryLine(
                          'Tarifa por hora',
                          '\$${controller.pricePerHour.toStringAsFixed(2)} USD',
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total a pagar',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '\$${controller.totalAmount.toStringAsFixed(2)} USD',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.telegram, size: 18, color: Colors.blue.shade600),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Al aprobar en PayPal, confirmaremos automáticamente tu cita y te notificaremos por Telegram.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0070BA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: controller.isProcessingPayment.value
                        ? null
                        : () {
                            Navigator.of(context).pop();
                            controller.startPayPalCheckout();
                          },
                    icon: const Icon(Icons.lock_outline),
                    label: const Text(
                      'Continuar a PayPal',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  Widget _summaryLine(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Reservar con ${controller.consultor.nombres}'),
      ),
      body: Obx(() {
        final hasPending = controller.pendingOrder.value != null;

        return Column(
          children: [
            // Cabecera del consultor + selector de fecha
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.indigo.shade50,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.indigo,
                    child: Text(
                      controller.consultor.nombres.isNotEmpty
                          ? controller.consultor.nombres[0].toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.consultor.fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${controller.pricePerHour.toStringAsFixed(2)} / hora • Puedes elegir varias',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        hasPending ? null : () => controller.pickDate(context),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(controller.formattedDate),
                  ),
                ],
              ),
            ),

            // Tarjeta de orden activa con temporizador y verificación automática
            if (hasPending)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  border: Border.all(color: Colors.amber.shade700),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Pago pendiente en PayPal',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.timer_outlined, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                controller.formattedCountdown,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.isVerifyingReturn.value
                          ? 'Verificando tu pago con PayPal...'
                          : 'Completa el pago en Chrome. Al volver a la app lo confirmaremos automáticamente.',
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: controller.isProcessingPayment.value
                                ? null
                                : () => controller.cancelPendingOrder(),
                            child: const Text('Cancelar'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: controller.openPayPalBrowser,
                            icon: const Icon(Icons.open_in_new, size: 15),
                            label: const Text('PayPal'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: controller.isProcessingPayment.value
                                ? null
                                : () => controller.confirmPayPalPayment(),
                            child: const Text('Verificar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            // Grid de horarios disponibles
            Expanded(
              child: controller.isLoadingSlots.value
                  ? const Center(child: CircularProgressIndicator())
                  : (controller.calendar.value == null ||
                          controller.calendar.value!.slots.isEmpty)
                      ? const Center(
                          child: Text('No hay horarios registrados para este día'),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.7,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: controller.calendar.value!.slots.length,
                          itemBuilder: (context, index) {
                            final slot =
                                controller.calendar.value!.slots[index];
                            final selected = controller.isSlotSelected(slot);

                            return InkWell(
                              onTap: (slot.available && !hasPending)
                                  ? () => controller.toggleSlot(slot)
                                  : null,
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: !slot.available
                                      ? Colors.grey.shade200
                                      : selected
                                          ? Colors.indigo
                                          : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    width: selected ? 1.8 : 1,
                                    color: !slot.available
                                        ? Colors.grey.shade300
                                        : selected
                                            ? Colors.indigo
                                            : Colors.indigo.shade200,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (selected) ...[
                                      const Icon(
                                        Icons.check_circle,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Text(
                                      slot.available
                                          ? slot.timeRange
                                          : '${slot.timeRange} (Ocupado)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: !slot.available
                                            ? Colors.grey
                                            : selected
                                                ? Colors.white
                                                : Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),

            // Barra inferior con resumen y botón de revisión
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            controller.selectedSlots.isEmpty
                                ? 'Selecciona 1 o más horas'
                                : '${controller.selectedSlots.length} cita(s) seleccionada(s)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            'Total: \$${controller.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: (controller.selectedSlots.isEmpty ||
                              controller.isProcessingPayment.value ||
                              hasPending)
                          ? null
                          : () => _openCheckoutSummarySheet(context),
                      icon: controller.isProcessingPayment.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.receipt_long),
                      label: const Text('Revisar y Pagar'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}