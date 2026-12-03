import 'package:get/get.dart';
import '../../data/models/pago_model.dart';
import '../../data/repositories/cliente_repository.dart';

class MyPagosController extends GetxController {
  final ClienteRepository _clienteRepository;

  MyPagosController(this._clienteRepository);

  final pagos = <PagoModel>[].obs;
  final isLoading = true.obs;

  double get totalGastado => pagos
      .where((p) => p.paymentStatus.toUpperCase() == 'COMPLETED')
      .fold(0.0, (sum, item) => sum + item.amount);

  @override
  void onInit() {
    super.onInit();
    fetchPayments();
  }

  Future<void> fetchPayments() async {
    isLoading.value = true;
    final list = await _clienteRepository.getMyPayments();
    pagos.assignAll(list);
    isLoading.value = false;
  }
}