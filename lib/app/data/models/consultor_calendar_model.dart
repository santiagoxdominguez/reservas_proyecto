class SlotModel {
  final String startTime;
  final String endTime;
  final bool available;
  final String? clientName;
  final String? clientEmail;
  final String? clientPhone;
  final double? totalAmount;

  SlotModel({
    required this.startTime,
    required this.endTime,
    required this.available,
    this.clientName,
    this.clientEmail,
    this.clientPhone,
    this.totalAmount,
  });

  String get timeRange => '$startTime - $endTime';

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    String? cName;
    String? cEmail;
    String? cPhone;
    double? amount;

    if (json['reservation'] is Map) {
      final res = json['reservation'];
      amount = double.tryParse(
          (res['total_amount'] ?? res['total_price'] ?? 0).toString());

      if (res['client'] is Map) {
        final client = res['client'];
        final nombres = client['nombres']?.toString() ?? '';
        final apellidos = client['apellidos']?.toString() ?? '';
        cName = '$nombres $apellidos'.trim();
        cEmail = client['email']?.toString();
        cPhone = client['telefono']?.toString();
      }
    }

    return SlotModel(
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      available: json['available'] == true || json['available'] == 1,
      clientName: cName,
      clientEmail: cEmail,
      clientPhone: cPhone,
      totalAmount: amount,
    );
  }
}

class ConsultorCalendarModel {
  final int consultantId;
  final String consultantName;
  final String date;
  final double pricePerHour;
  final List<SlotModel> slots;

  ConsultorCalendarModel({
    required this.consultantId,
    required this.consultantName,
    required this.date,
    required this.pricePerHour,
    required this.slots,
  });

  factory ConsultorCalendarModel.fromJson(Map<String, dynamic> json) {
    return ConsultorCalendarModel(
      consultantId: json['consultant_id'] ?? 0,
      consultantName: json['consultant_name'] ?? '',
      date: json['date'] ?? '',
      pricePerHour:
          double.tryParse((json['price_per_hour'] ?? 50).toString()) ?? 50.0,
      slots: json['slots'] != null
          ? List<SlotModel>.from(json['slots'].map((x) => SlotModel.fromJson(x)))
          : [],
    );
  }
}