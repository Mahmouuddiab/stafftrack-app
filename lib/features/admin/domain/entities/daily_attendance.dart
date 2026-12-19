class DailyAttendance {
  final String date;
  final bool isWeekend;
  final int total;
  final int present;
  final int late;
  final int absent;
  final List<DailyAttendanceItem> items;

  const DailyAttendance({
    required this.date,
    required this.isWeekend,
    required this.total,
    required this.present,
    required this.late,
    required this.absent,
    required this.items,
  });

  factory DailyAttendance.fromJson(Map<String, dynamic> json) =>
      DailyAttendance(
        date: json['date'] as String,
        isWeekend: json['isWeekend'] == true,
        total: (json['total'] as num?)?.toInt() ?? 0,
        present: (json['present'] as num?)?.toInt() ?? 0,
        late: (json['late'] as num?)?.toInt() ?? 0,
        absent: (json['absent'] as num?)?.toInt() ?? 0,
        items: ((json['items'] as List?) ?? [])
            .map((e) => DailyAttendanceItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class DailyAttendanceItem {
  final int employeeId;
  final String employeeNumber;
  final String name;
  final String status;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final bool isLate;
  final bool isEarlyLeave;

  const DailyAttendanceItem({
    required this.employeeId,
    required this.employeeNumber,
    required this.name,
    required this.status,
    this.checkIn,
    this.checkOut,
    required this.isLate,
    required this.isEarlyLeave,
  });

  factory DailyAttendanceItem.fromJson(Map<String, dynamic> json) {
    DateTime? date(dynamic v) => v is String ? DateTime.parse(v).toLocal() : null;

    return DailyAttendanceItem(
      employeeId: (json['employeeId'] as num).toInt(),
      employeeNumber: json['employeeNumber']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      checkIn: date(json['checkIn']),
      checkOut: date(json['checkOut']),
      isLate: json['isLate'] == true,
      isEarlyLeave: json['isEarlyLeave'] == true,
    );
  }
}
