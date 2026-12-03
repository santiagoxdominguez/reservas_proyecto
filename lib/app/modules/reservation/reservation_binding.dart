import 'package:get/get.dart';
import '../../data/repositories/consultor_repository.dart';
import '../../data/repositories/pago_repository.dart';
import 'reservation_controller.dart';

class ReservationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => ReservationController(
        Get.find<ConsultorRepository>(),
        Get.find<PagoRepository>(),
      ),
    );
  }
}