import 'package:get/get.dart';
import 'data/providers/auth_provider.dart';
import 'data/repositories/auth_repository.dart';
import 'services/storage_service.dart';

class GlobalBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StorageService>(() => StorageService(), fenix: true);
    Get.lazyPut<AuthProvider>(() => AuthProvider(), fenix: true);
    Get.lazyPut<AuthRepository>(
      () => AuthRepository(Get.find<AuthProvider>(), Get.find<StorageService>()),
      fenix: true,
    );
  }
}