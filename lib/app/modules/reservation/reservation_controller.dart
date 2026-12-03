import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/consultor_calendar_model.dart';
import '../../data/models/consultor_model.dart';
import '../../data/models/pago_model.dart';
import '../../data/repositories/consultor_repository.dart';
import '../../data/repositories/pago_repository.dart';

class ReservationController extends GetxController with WidgetsBindingObserver {
  final ConsultorRepository _consultorRepository;
  final PagoRepository _pagoRepository;

  ReservationController(this._consultorRepository, this._pagoRepository);

  late final ConsultorModel consultor;

  final selectedDate = DateTime.now().obs;
  final calendar = Rxn<ConsultorCalendarModel>();
  final selectedSlots = <SlotModel>[].obs;

  final isLoadingSlots = true.obs;
  final isProcessingPayment = false.obs;
  final isVerifyingReturn = false.obs;
  final pendingOrder = Rxn<PayPalOrderModel>();

  // Temporizador de 10 minutos para completar el pago en PayPal
  final remainingSeconds = 600.obs;
  Timer? _countdownTimer;
  bool _openedExternalBrowser = false;

  String get formattedDate {
    final d = selectedDate.value;
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  String get readableDate {
    const months = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    final d = selectedDate.value;
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String get formattedCountdown {
    final mins = (remainingSeconds.value ~/ 60).toString().padLeft(2, '0');
    final secs = (remainingSeconds.value % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  double get pricePerHour => calendar.value?.pricePerHour ?? 50.0;
  double get totalAmount => pricePerHour * selectedSlots.length;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    consultor = Get.arguments as ConsultorModel;
    loadCalendar();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopCountdown();
    super.onClose();
  }

  /// Detecta cuando el usuario regresa de Chrome a la app para verificar el pago
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _openedExternalBrowser &&
        pendingOrder.value != null &&
        !isProcessingPayment.value) {
      _openedExternalBrowser = false;
      confirmPayPalPayment(silentIfPending: true);
    }
  }

  void _startCountdown() {
    _stopCountdown();
    remainingSeconds.value = 600;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value <= 1) {
        timer.cancel();
        cancelPendingOrder(expired: true);
      } else {
        remainingSeconds.value--;
      }
    });
  }

  void _stopCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  Future<void> pickDate(BuildContext context) async {
    if (pendingOrder.value != null) return;

    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 90)),
    );

    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
      selectedSlots.clear();
      await loadCalendar();
    }
  }

  Future<void> loadCalendar() async {
    isLoadingSlots.value = true;
    selectedSlots.clear();

    final result = await _consultorRepository.getConsultantCalendar(
      consultantId: consultor.id,
      date: formattedDate,
    );

    calendar.value = result;
    isLoadingSlots.value = false;
  }

  bool isSlotSelected(SlotModel slot) {
    return selectedSlots.any((s) => s.startTime == slot.startTime);
  }

  void toggleSlot(SlotModel slot) {
    if (!slot.available || pendingOrder.value != null) return;

    if (isSlotSelected(slot)) {
      selectedSlots.removeWhere((s) => s.startTime == slot.startTime);
    } else {
      selectedSlots.add(slot);
      selectedSlots.sort((a, b) => a.startTime.compareTo(b.startTime));
    }
  }

  Future<void> openPayPalBrowser() async {
    final order = pendingOrder.value;
    if (order == null || order.approveUrl.isEmpty) return;

    _openedExternalBrowser = true;
    final uri = Uri.parse(order.approveUrl);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  /// Crea la orden en PayPal y abre la URL de aprobación
  Future<void> startPayPalCheckout() async {
    if (selectedSlots.isEmpty) return;

    isProcessingPayment.value = true;

    final hoursPayload = selectedSlots.map((s) => s.startTime).toList();

    final response = await _pagoRepository.createOrder(
      consultantId: consultor.id,
      reservationDate: formattedDate,
      slots: hoursPayload,
    );

    isProcessingPayment.value = false;

    if (response['success'] != true || response['data'] is! Map) {
      String detail = response['message']?.toString() ??
          'No se pudo iniciar el pago con PayPal.';
      if (response['errors'] is Map) {
        final errorsMap = response['errors'] as Map;
        final firstError = errorsMap.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          detail = firstError.first.toString();
        }
      }

      Get.snackbar(
        'No se pudo generar la orden',
        detail,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    final order = PayPalOrderModel.fromJson(
      Map<String, dynamic>.from(response['data']),
    );

    if (order.approveUrl.isEmpty) {
      Get.snackbar(
        'Error en PayPal',
        'La orden se creó pero no devolvió el enlace de aprobación.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
      return;
    }

    pendingOrder.value = order;
    _startCountdown();
    await openPayPalBrowser();
  }

  /// Confirma la captura de PayPal en Laravel (dispara notificación por Telegram)
  Future<void> confirmPayPalPayment({bool silentIfPending = false}) async {
    final order = pendingOrder.value;
    if (order == null) return;

    isProcessingPayment.value = true;
    isVerifyingReturn.value = silentIfPending;

    final res = await _pagoRepository.captureOrder(order.orderId);

    isProcessingPayment.value = false;
    isVerifyingReturn.value = false;

    if (res['success'] == true) {
      _stopCountdown();
      final bookedSlots = List<SlotModel>.from(selectedSlots);
      final paidTotal = totalAmount;
      pendingOrder.value = null;

      await _showSuccessReceiptDialog(
        orderId: order.orderId,
        bookedSlots: bookedSlots,
        paidTotal: paidTotal,
      );
    } else if (!silentIfPending) {
      Get.snackbar(
        'Pago aún pendiente',
        res['message']?.toString() ??
            'Completa primero la aprobación en PayPal y vuelve a confirmar.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _showSuccessReceiptDialog({
    required String orderId,
    required List<SlotModel> bookedSlots,
    required double paidTotal,
  }) async {
    await Get.dialog(
      barrierDismissible: false,
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green.shade600,
                  size: 52,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '¡Reserva Confirmada!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Tu pago fue procesado y enviamos los detalles a tu Telegram.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const Divider(height: 24),
              _receiptRow('Consultor', consultor.fullName),
              _receiptRow('Fecha', readableDate),
              _receiptRow(
                bookedSlots.length > 1
                    ? 'Horarios (${bookedSlots.length})'
                    : 'Horario',
                bookedSlots.map((s) => s.timeRange).join('\n'),
              ),
              _receiptRow('Orden PayPal', orderId),
              _receiptRow(
                'Total pagado',
                '\$${paidTotal.toStringAsFixed(2)} USD',
                isBold: true,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Get.back(); // Cierra el diálogo de comprobante
                    Get.back(); // Regresa a Home sin recrear DashboardController
                  },
                  child: const Text(
                    'Volver al inicio',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: isBold ? Colors.indigo : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Cancela la orden pendiente de PayPal y libera los horarios
  Future<void> cancelPendingOrder({bool expired = false}) async {
    final order = pendingOrder.value;
    if (order == null) return;

    _stopCountdown();
    isProcessingPayment.value = true;
    await _pagoRepository.cancelOrder(order.orderId);
    isProcessingPayment.value = false;

    pendingOrder.value = null;
    await loadCalendar();

    if (expired) {
      Get.snackbar(
        'Tiempo expirado',
        'La orden expiró y los horarios fueron liberados.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    }
  }
}