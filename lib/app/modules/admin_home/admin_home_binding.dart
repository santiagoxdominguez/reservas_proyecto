import 'package:get/get.dart';
import '../../data/repositories/admin_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cliente_repository.dart';
import '../myperfil/myperfil_controller.dart';
import 'admin_home_controller.dart';

class AdminHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AdminHomeController(Get.find<AdminRepository>()));
    Get.lazyPut(() => MyPerfilController(
          Get.find<ClienteRepository>(),
          Get.find<AuthRepository>(),
        ));
  }
}