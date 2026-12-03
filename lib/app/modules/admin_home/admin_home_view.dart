import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../myperfil/myperfil_view.dart';
import 'admin_home_controller.dart';

class AdminHomeView extends GetView<AdminHomeController> {
  const AdminHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildOverviewTab(),
      _buildUsersTab(context),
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
              icon: Icon(Icons.analytics_outlined),
              selectedIcon: Icon(Icons.analytics),
              label: 'Resumen',
            ),
            NavigationDestination(
              icon: Icon(Icons.manage_accounts_outlined),
              selectedIcon: Icon(Icons.manage_accounts),
              label: 'Usuarios',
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

  Widget _buildOverviewTab() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Administrador'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadOverview,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingDashboard.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final m = controller.metrics;
        return RefreshIndicator(
          onRefresh: controller.loadOverview,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Tarjeta principal de ingresos
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepPurple.shade700,
                      Colors.indigo.shade500
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ingresos totales confirmados',
                      style: TextStyle(color: Colors.white70, fontSize: 13.5),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${m['total_revenue'] ?? '0.00'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _miniStat('Confirmadas',
                            '${m['confirmed_reservations'] ?? 0}'),
                        _miniStat('Canceladas',
                            '${m['cancelled_reservations'] ?? 0}'),
                        _miniStat('Consultores',
                            '${m['total_consultants'] ?? 0}'),
                        _miniStat('Clientes', '${m['total_clients'] ?? 0}'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Todas las reservaciones',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Filtros rápidos de estado
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Todas'),
                    selected: controller.selectedStatus.value == '',
                    onSelected: (_) => controller.filterReservations(''),
                  ),
                  ChoiceChip(
                    label: const Text('Confirmadas'),
                    selected: controller.selectedStatus.value == 'confirmada',
                    onSelected: (_) =>
                        controller.filterReservations('confirmada'),
                  ),
                  ChoiceChip(
                    label: const Text('Canceladas'),
                    selected: controller.selectedStatus.value == 'cancelada',
                    onSelected: (_) =>
                        controller.filterReservations('cancelada'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (controller.reservations.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(child: Text('No hay reservaciones registradas.')),
                )
              else
                ...controller.reservations.map((r) {
                  final clientName =
                      r.client?.fullName ?? 'Cliente #${r.userId}';
                  final consultantName =
                      r.consultant?.fullName ?? 'Consultor #${r.consultantId}';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${r.formattedDate} • ${r.formattedStartTime}-${r.formattedEndTime}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '\$${r.totalPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: r.isCancelled
                                      ? Colors.red
                                      : Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Cliente: $clientName'),
                          Text('Consultor: $consultantName'),
                          const SizedBox(height: 4),
                          Text(
                            'Estado: ${r.reservationStatus.toUpperCase()} (${r.paymentStatus})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: r.isCancelled ? Colors.red : Colors.indigo,
                            ),
                          ),
                        ],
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

  Widget _miniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
        ),
      ],
    );
  }

  Widget _buildUsersTab(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Usuarios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchUsers,
          ),
        ],
      ),
      body: Obx(() {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: controller.searchController,
                onSubmitted: (_) => controller.fetchUsers(),
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o correo...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: controller.fetchUsers,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Todos'),
                    selected: controller.selectedRoleFilter.value == null,
                    onSelected: (_) => controller.filterUsersByRole(null),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Admins'),
                    selected: controller.selectedRoleFilter.value == 1,
                    onSelected: (_) => controller.filterUsersByRole(1),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Consultores'),
                    selected: controller.selectedRoleFilter.value == 2,
                    onSelected: (_) => controller.filterUsersByRole(2),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Clientes'),
                    selected: controller.selectedRoleFilter.value == 3,
                    onSelected: (_) => controller.filterUsersByRole(3),
                  ),
                ],
              ),
            ),
            Expanded(
              child: controller.isLoadingUsers.value
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: controller.fetchUsers,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: controller.users.length,
                        itemBuilder: (_, index) {
                          final u = controller.users[index];
                          final userRolId = u.rolId ?? 3;
                          final rColor = controller.roleColor(userRolId);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: rColor.withValues(alpha: 0.15),
                                child: Text(
                                  u.nombres.isNotEmpty
                                      ? u.nombres[0].toUpperCase()
                                      : 'U',
                                  style: TextStyle(
                                    color: rColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                u.fullName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(u.email),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: rColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      controller.roleLabel(userRolId),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: rColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              trailing: PopupMenuButton<int>(
                                tooltip: 'Cambiar rol',
                                icon: const Icon(Icons.more_vert),
                                onSelected: (newRole) =>
                                    controller.changeUserRole(u, newRole),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 1,
                                    child: Text('Hacer Administrador'),
                                  ),
                                  PopupMenuItem(
                                    value: 2,
                                    child: Text('Hacer Consultor'),
                                  ),
                                  PopupMenuItem(
                                    value: 3,
                                    child: Text('Hacer Cliente'),
                                  ),
                                ],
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
}