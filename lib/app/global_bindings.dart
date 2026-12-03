import 'package:get/get.dart';
import 'data/providers/admin_provider.dart';
import 'data/providers/auth_provider.dart';
import 'data/providers/cliente_provider.dart';
import 'data/providers/consultor_provider.dart';
import 'data/providers/pago_provider.dart';
import 'data/repositories/admin_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/cliente_repository.dart';
import 'data/repositories/consultor_repository.dart';
import 'data/repositories/pago_repository.dart';
import 'services/storage_service.dart';

class GlobalBindings extends Bindings {
  @override
  void dependencies() {
    // Servicio de sesión
    Get.put<StorageService>(StorageService(), permanent: true);

    // Providers
    Get.lazyPut<AuthProvider>(() => AuthProvider(), fenix: true);
    Get.lazyPut<ConsultorProvider>(() => ConsultorProvider(), fenix: true);
    Get.lazyPut<ClienteProvider>(() => ClienteProvider(), fenix: true);
    Get.lazyPut<PagoProvider>(() => PagoProvider(), fenix: true);
    Get.lazyPut<AdminProvider>(() => AdminProvider(), fenix: true);

    // Repositories
    Get.lazyPut<AuthRepository>(
      () => AuthRepository(
        Get.find<AuthProvider>(),
        Get.find<StorageService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ConsultorRepository>(
      () => ConsultorRepository(
        Get.find<ConsultorProvider>(),
        Get.find<StorageService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<ClienteRepository>(
      () => ClienteRepository(
        Get.find<ClienteProvider>(),
        Get.find<StorageService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<PagoRepository>(
      () => PagoRepository(
        Get.find<PagoProvider>(),
        Get.find<StorageService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<AdminRepository>(
      () => AdminRepository(
        Get.find<AdminProvider>(),
        Get.find<StorageService>(),
      ),
      fenix: true,
    );
  }
}