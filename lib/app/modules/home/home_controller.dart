import 'package:get/get.dart';
import '../mypagos/mypagos_controller.dart';
import '../myperfil/myperfil_controller.dart';
import '../myreservation/myreservation_controller.dart';

class HomeController extends GetxController {
  final currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
    if (index == 1 && Get.isRegistered<MyReservationController>()) {
      Get.find<MyReservationController>().fetchReservations();
    } else if (index == 2 && Get.isRegistered<MyPagosController>()) {
      Get.find<MyPagosController>().fetchPayments();
    } else if (index == 3 && Get.isRegistered<MyPerfilController>()) {
      Get.find<MyPerfilController>().fetchProfile();
    }
  }
}