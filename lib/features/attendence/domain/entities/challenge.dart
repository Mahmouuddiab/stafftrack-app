class Challenge {
  final String nonce;
  final DateTime expiresAtUtc;

  const Challenge({required this.nonce, required this.expiresAtUtc});

  factory Challenge.fromJson(Map<String, dynamic> json) => Challenge(
    nonce: json['nonce'] as String,
    expiresAtUtc: DateTime.parse(json['expiresAtUtc'] as String).toUtc(),
  );
}
