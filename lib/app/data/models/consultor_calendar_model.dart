class SlotModel {
  final String startTime;
  final String endTime;
  final bool available;

  SlotModel({
    required this.startTime,
    required this.endTime,
    required this.available,
  });

  String get timeRange => '$startTime - $endTime';

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    return SlotModel(
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      available: json['available'] == true || json['available'] == 1,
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
      pricePerHour: double.tryParse((json['price_per_hour'] ?? 50).toString()) ?? 50.0,
      slots: json['slots'] != null
          ? List<SlotModel>.from(json['slots'].map((x) => SlotModel.fromJson(x)))
          : [],
    );
  }
}