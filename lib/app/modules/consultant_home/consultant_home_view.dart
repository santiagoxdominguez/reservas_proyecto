import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../myperfil/myperfil_view.dart';
import 'consultant_home_controller.dart';

class ConsultantHomeView extends GetView<ConsultantHomeController> {
  const ConsultantHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildAgendaTab(context),
      _buildReservationsTab(context),
      const MyPerfilView(),
    ];

    return Obx(() {
      return Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.currentIndex.value,
          onDestinationSelected: controller.changeTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Mi Agenda',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_available_outlined),
              selectedIcon: Icon(Icons.event_available),
              label: 'Mis Citas',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Mi Perfil',
            ),
          ],
        ),
      );
    });
  }

  void _showClientDetailSheet(
    BuildContext context, {
    required String clientName,
    required String date,
    required String timeRange,
    String? email,
    String? phone,
    double? amount,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(
                      clientName.isNotEmpty
                          ? clientName[0].toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          clientName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Cita confirmada y pagada',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (amount != null && amount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '\$${amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.event, size: 18, color: Colors.indigo),
                  const SizedBox(width: 8),
                  Text('Fecha: $date   •   $timeRange'),
                ],
              ),
              if (email != null && email.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.email_outlined,
                        size: 18, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Expanded(child: Text(email)),
                    IconButton(
                      tooltip: 'Copiar correo',
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () => controller.copyText('Correo', email),
                    ),
                  ],
                ),
              ],
              if (phone != null && phone.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone_outlined,
                        size: 18, color: Colors.indigo),
                    const SizedBox(width: 8),
                    Expanded(child: Text(phone)),
                    IconButton(
                      tooltip: 'Copiar teléfono',
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () => controller.copyText('Teléfono', phone),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildAgendaTab(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Agenda'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchMyCalendar,
          ),
        ],
      ),
      body: Obx(() {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () => controller.pickDate(context),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.indigo.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.date_range, color: Colors.indigo),
                          const SizedBox(width: 10),
                          Text(
                            'Fecha: ${controller.formattedSelectedDate}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Cambiar',
                        style: TextStyle(
                          color: Colors.indigo,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: controller.isLoadingCalendar.value
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: controller.fetchMyCalendar,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount:
                            controller.calendar.value?.slots.length ?? 0,
                        itemBuilder: (_, index) {
                          final slot = controller.calendar.value!.slots[index];
                          final occupied = !slot.available;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            color: occupied ? Colors.indigo.shade50 : null,
                            child: ListTile(
                              onTap: occupied
                                  ? () => _showClientDetailSheet(
                                        context,
                                        clientName:
                                            slot.clientName ?? 'Cliente',
                                        date: controller.formattedSelectedDate,
                                        timeRange: slot.timeRange,
                                        email: slot.clientEmail,
                                        phone: slot.clientPhone,
                                        amount: slot.totalAmount ??
                                            controller
                                                .calendar.value?.pricePerHour,
                                      )
                                  : null,
                              leading: Icon(
                                occupied
                                    ? Icons.person_pin
                                    : Icons.check_circle_outline,
                                color: occupied ? Colors.indigo : Colors.green,
                              ),
                              title: Text(
                                slot.timeRange,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                occupied
                                    ? 'Cliente: ${slot.clientName ?? 'Reservado'}${slot.clientPhone != null && slot.clientPhone!.isNotEmpty ? ' • ${slot.clientPhone}' : ''}'
                                    : 'Horario disponible',
                              ),
                              trailing: Chip(
                                label: Text(
                                  occupied ? 'Ocupado' : 'Libre',
                                  style: TextStyle(
                                    color: occupied
                                        ? Colors.white
                                        : Colors.green.shade900,
                                    fontSize: 12,
                                  ),
                                ),
                                backgroundColor: occupied
                                    ? Colors.indigo
                                    : Colors.green.shade100,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildReservationsTab(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Citas de Clientes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchMyReservations,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingReservations.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: controller.fetchMyReservations,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Tarjeta de resumen de métricas del consultor
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo.shade600, Colors.indigo.shade400],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Citas confirmadas',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${controller.totalConfirmedCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 40,
                      color: Colors.white24,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ingresos totales',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${controller.totalRevenue.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              if (controller.reservations.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: Center(
                    child: Text('Aún no tienes citas confirmadas.'),
                  ),
                )
              else
                ...controller.reservations.map((r) {
                  final clientName =
                      r.client?.fullName ?? 'Cliente #${r.userId}';
                  final timeRange =
                      '${r.formattedStartTime} - ${r.formattedEndTime}';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _showClientDetailSheet(
                        context,
                        clientName: clientName,
                        date: r.formattedDate,
                        timeRange: timeRange,
                        email: r.client?.email,
                        phone: r.client?.telefono,
                        amount: r.totalPrice,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  clientName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '\$${r.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Fecha: ${r.formattedDate}  |  Hora: $timeRange'),
                            if (r.client?.email != null &&
                                r.client!.email.isNotEmpty)
                              Text('Correo: ${r.client!.email}'),
                            if (r.client?.telefono != null &&
                                r.client!.telefono.isNotEmpty)
                              Text('Teléfono: ${r.client!.telefono}'),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }
}