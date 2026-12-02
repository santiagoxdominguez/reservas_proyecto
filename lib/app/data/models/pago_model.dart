import 'consultor_reservation_model.dart';

class PagoModel {
  final int id;
  final int reservationId;
  final String transactionId;
  final String? payerId;
  final String? payerEmail;
  final String paymentStatus;
  final double amount;
  final String? createdAt;
  final ConsultorReservationModel? reservation;

  PagoModel({
    required this.id,
    required this.reservationId,
    required this.transactionId,
    this.payerId,
    this.payerEmail,
    required this.paymentStatus,
    required this.amount,
    this.createdAt,
    this.reservation,
  });

  factory PagoModel.fromJson(Map<String, dynamic> json) {
    return PagoModel(
      id: json['id'] ?? 0,
      reservationId: json['reservation_id'] ?? 0,
      transactionId: json['transaction_id']?.toString() ?? '',
      payerId: json['payer_id']?.toString(),
      payerEmail: json['payer_email']?.toString(),
      paymentStatus: json['payment_status'] ?? 'COMPLETED',
      amount: double.tryParse((json['amount'] ?? 0).toString()) ?? 0.0,
      createdAt: json['created_at']?.toString(),
      reservation: json['reservation'] != null
          ? ConsultorReservationModel.fromJson(json['reservation'])
          : null,
    );
  }
}

class PayPalOrderModel {
  final String orderId;
  final String status;
  final String approveUrl;
  final String totalAmount;
  final List<int> reservationIds;

  PayPalOrderModel({
    required this.orderId,
    required this.status,
    required this.approveUrl,
    required this.totalAmount,
    required this.reservationIds,
  });

  factory PayPalOrderModel.fromJson(Map<String, dynamic> json) {
    return PayPalOrderModel(
      orderId: json['order_id'] ?? '',
      status: json['status'] ?? '',
      approveUrl: json['approve_url'] ?? '',
      totalAmount: json['total_amount']?.toString() ?? '0.00',
      reservationIds: json['reservation_ids'] != null
          ? List<int>.from(
              json['reservation_ids'].map((x) => int.parse(x.toString())),
            )
          : [],
    );
  }
}