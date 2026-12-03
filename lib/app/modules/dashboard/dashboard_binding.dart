import 'package:get/get.dart';
import '../../data/repositories/consultor_repository.dart';
import 'dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DashboardController(Get.find<ConsultorRepository>()));
  }
}