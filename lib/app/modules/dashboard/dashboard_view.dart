import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/consultor_model.dart';
import '../../routes/app_routes.dart';
import 'dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultores Disponibles'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: controller.logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Obx(
              () => TextField(
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Buscar consultor por nombre o correo...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: controller.clearSearch,
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.consultants.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => controller.fetchConsultants(refresh: true),
                  child: ListView(
                    children: const [
                      SizedBox(height: 120),
                      Icon(Icons.person_search, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Center(
                        child: Text(
                          'No se encontraron consultores',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.fetchConsultants(refresh: true),
                child: ListView.builder(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.consultants.length +
                      (controller.isLoadingMore.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == controller.consultants.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final consultor = controller.consultants[index];
                    return _ConsultorCard(consultor: consultor);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ConsultorCard extends StatelessWidget {
  final ConsultorModel consultor;
  const _ConsultorCard({required this.consultor});

  @override
  Widget build(BuildContext context) {
    final initials = consultor.nombres.isNotEmpty
        ? consultor.nombres[0].toUpperCase()
        : 'C';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.indigo.shade100,
              backgroundImage: (consultor.foto != null &&
                      consultor.foto!.startsWith('http'))
                  ? NetworkImage(consultor.foto!)
                  : null,
              child: (consultor.foto == null ||
                      !consultor.foto!.startsWith('http'))
                  ? Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    consultor.fullName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    consultor.email,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  if (consultor.telefono.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      consultor.telefono,
                      style:
                          TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => Get.toNamed(
                AppRoutes.reservation,
                arguments: consultor,
              ),
              child: const Text('Reservar'),
            ),
          ],
        ),
      ),
    );
  }
}