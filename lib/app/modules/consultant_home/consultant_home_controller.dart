import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../data/models/consultor_calendar_model.dart';
import '../../data/models/consultor_reservation_model.dart';
import '../../data/repositories/consultor_repository.dart';

class ConsultantHomeController extends GetxController {
  final ConsultorRepository _consultorRepository;
  ConsultantHomeController(this._consultorRepository);

  final currentIndex = 0.obs;

  // Tab 0: Mi Agenda (/consultant/calendar)
  final selectedDate = DateTime.now().obs;
  final isLoadingCalendar = false.obs;
  final calendar = Rxn<ConsultorCalendarModel>();

  // Tab 1: Mis Citas (/consultant/reservations)
  final isLoadingReservations = false.obs;
  final reservations = <ConsultorReservationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyCalendar();
    fetchMyReservations();
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String get formattedSelectedDate => _formatDate(selectedDate.value);

  int get totalConfirmedCount => reservations.length;

  double get totalRevenue =>
      reservations.fold(0.0, (sum, item) => sum + item.totalPrice);

  Future pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      selectedDate.value = picked;
      await fetchMyCalendar();
    }
  }

  Future fetchMyCalendar() async {
    isLoadingCalendar.value = true;
    final data = await _consultorRepository.getMyCalendar(
      date: formattedSelectedDate,
    );
    if (data != null) {
      calendar.value = data;
    }
    isLoadingCalendar.value = false;
  }

  Future fetchMyReservations() async {
    isLoadingReservations.value = true;
    final list = await _consultorRepository.getConsultantReservations();
    reservations.assignAll(list);
    isLoadingReservations.value = false;
  }

  Future copyText(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    Get.snackbar(
      '$label copiado',
      value,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
}