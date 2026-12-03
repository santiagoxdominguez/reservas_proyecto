import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/pago_model.dart';
import 'mypagos_controller.dart';

class MyPagosView extends GetView<MyPagosController> {
  const MyPagosView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pagos'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchPayments,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // Resumen superior de pagos
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo.shade700, Colors.indigo.shade500],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total pagado en PayPal',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${controller.totalGastado.toStringAsFixed(2)} USD',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${controller.pagos.length} recibo(s)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Listado de recibos
            Expanded(
              child: controller.pagos.isEmpty
                  ? RefreshIndicator(
                      onRefresh: controller.fetchPayments,
                      child: ListView(
                        children: [
                          const SizedBox(height: 110),
                          Icon(Icons.receipt_long,
                              size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              'Aún no tienes pagos registrados',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: controller.fetchPayments,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.pagos.length,
                        itemBuilder: (context, index) {
                          return _PagoCard(pago: controller.pagos[index]);
                        },
                      ),
                    ),
            ),
          ],
        );
      }),
    );
  }
}

class _PagoCard extends StatelessWidget {
  final PagoModel pago;
  const _PagoCard({required this.pago});

  @override
  Widget build(BuildContext context) {
    final isCompleted = pago.paymentStatus.toUpperCase() == 'COMPLETED';
    final badgeColor =
        isCompleted ? Colors.green.shade700 : Colors.orange.shade800;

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
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.payment, color: Color(0xFF0070BA)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '\$${pago.amount.toStringAsFixed(2)} USD',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Reserva #${pago.reservationId}',
                        style: TextStyle(
                          fontSize: 12.5,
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
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pago.paymentStatus.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            if (pago.reservation != null) ...[
              Text(
                'Consultor: ${pago.reservation!.consultant?.fullName ?? '#${pago.reservation!.consultantId}'}',
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(
                'Fecha cita: ${pago.reservation!.formattedDate} (${pago.reservation!.formattedStartTime} - ${pago.reservation!.formattedEndTime})',
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 6),
            ],
            Text(
              'ID Transacción: ${pago.transactionId}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            if (pago.payerEmail != null && pago.payerEmail!.isNotEmpty)
              Text(
                'Cuenta PayPal: ${pago.payerEmail}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
          ],
        ),
      ),
    );
  }
}