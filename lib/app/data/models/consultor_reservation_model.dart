import 'consultor_model.dart';
import 'user_model.dart';

class ConsultorReservationModel {
  final int id;
  final int userId;
  final int consultantId;
  final String reservationDate;
  final String startTime;
  final String endTime;
  final double totalPrice;
  final String reservationStatus;
  final String paymentStatus;
  final String? paypalOrderId;
  final String? cancellationReason;
  final ConsultorModel? consultant;
  final UserModel? client;

  ConsultorReservationModel({
    required this.id,
    required this.userId,
    required this.consultantId,
    required this.reservationDate,
    required this.startTime,
    required this.endTime,
    required this.totalPrice,
    required this.reservationStatus,
    required this.paymentStatus,
    this.paypalOrderId,
    this.cancellationReason,
    this.consultant,
    this.client,
  });

  String get formattedDate =>
      reservationDate.contains('T') ? reservationDate.split('T').first : reservationDate;

  String get formattedStartTime =>
      startTime.length >= 5 ? startTime.substring(0, 5) : startTime;

  String get formattedEndTime =>
      endTime.length >= 5 ? endTime.substring(0, 5) : endTime;

  bool get isConfirmed => reservationStatus.toLowerCase() == 'confirmada';
  bool get isCancelled => reservationStatus.toLowerCase() == 'cancelada';

  factory ConsultorReservationModel.fromJson(Map<String, dynamic> json) {
    return ConsultorReservationModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      consultantId: json['consultant_id'] ?? 0,
      reservationDate: json['reservation_date']?.toString() ?? '',
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
      totalPrice: double.tryParse((json['total_price'] ?? json['total_amount'] ?? 0).toString()) ?? 0.0,
      reservationStatus: json['reservation_status'] ?? 'pendiente',
      paymentStatus: json['payment_status'] ?? 'pendiente',
      paypalOrderId: json['paypal_order_id'],
      cancellationReason: json['cancellation_reason'],
      consultant: json['consultant'] != null
          ? ConsultorModel.fromJson(json['consultant'])
          : null,
      client: json['client'] != null
          ? UserModel.fromJson(json['client'])
          : null,
    );
  }
}