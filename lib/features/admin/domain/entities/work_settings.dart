class WorkSettings {
  final String workStart;
  final String workEnd;
  final int graceMinutes;
  final double officeLat;
  final double officeLng;
  final int radiusM;

  const WorkSettings({
    required this.workStart,
    required this.workEnd,
    required this.graceMinutes,
    required this.officeLat,
    required this.officeLng,
    required this.radiusM,
  });

  factory WorkSettings.fromJson(Map<String, dynamic> json) => WorkSettings(
    workStart: json['workStart'] as String,
    workEnd: json['workEnd'] as String,
    graceMinutes: (json['graceMinutes'] as num).toInt(),
    officeLat: (json['officeLat'] as num).toDouble(),
    officeLng: (json['officeLng'] as num).toDouble(),
    radiusM: (json['radiusM'] as num).toInt(),
  );

  Map<String, dynamic> toJson() => {
    'workStart': workStart,
    'workEnd': workEnd,
    'graceMinutes': graceMinutes,
    'officeLat': officeLat,
    'officeLng': officeLng,
    'radiusM': radiusM,
  };
}
