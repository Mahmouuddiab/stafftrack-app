class AttendanceRecord {
  final int id;
  final String workDate;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final bool isLate;
  final bool isEarlyLeave;

  const AttendanceRecord({
    required this.id,
    required this.workDate,
    this.checkIn,
    this.checkOut,
    required this.isLate,
    required this.isEarlyLeave,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    DateTime? date(dynamic value) =>
        value is String ? DateTime.parse(value).toLocal() : null;

    return AttendanceRecord(
      id: (json['id'] as num).toInt(),
      workDate: json['workDate'] as String,
      checkIn: date(json['checkIn']),
      checkOut: date(json['checkOut']),
      isLate: json['isLate'] == true,
      isEarlyLeave: json['isEarlyLeave'] == true,
    );
  }
}
