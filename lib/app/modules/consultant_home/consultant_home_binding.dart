import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../data/repositories/consultor_repository.dart';
import '../myperfil/myperfil_controller.dart';
import 'consultant_home_controller.dart';

class ConsultantHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
        () => ConsultantHomeController(Get.find<ConsultorRepository>()));
    Get.lazyPut(() => MyPerfilController(
          Get.find<ClienteRepository>(),
          Get.find<AuthRepository>(),
        ));
  }
}