import 'package:get/get.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/cliente_repository.dart';
import '../../data/repositories/consultor_repository.dart';
import '../dashboard/dashboard_controller.dart';
import '../mypagos/mypagos_controller.dart';
import '../myperfil/myperfil_controller.dart';
import '../myreservation/myreservation_controller.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => DashboardController(Get.find<ConsultorRepository>()));
    Get.lazyPut(() => MyReservationController(Get.find<ClienteRepository>()));
    Get.lazyPut(() => MyPagosController(Get.find<ClienteRepository>()));
    Get.lazyPut(() => MyPerfilController(
          Get.find<ClienteRepository>(),
          Get.find<AuthRepository>(),
        ));
  }
}