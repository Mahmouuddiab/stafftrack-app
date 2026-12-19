import 'dart:convert';

class JwtInfo {
  final String? role;
  final DateTime? expiresAtUtc;

  const JwtInfo({this.role, this.expiresAtUtc});

  bool get isExpired =>
      expiresAtUtc == null || !DateTime.now().toUtc().isBefore(expiresAtUtc!);

  bool get isAdmin => role?.toLowerCase() == 'admin';
}

/// Reads the claims only. The server still validates the token on every request.
JwtInfo? decodeJwt(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;

    final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    final map = jsonDecode(payload) as Map<String, dynamic>;
    final exp = map['exp'];

    return JwtInfo(
      role: map['role']?.toString(),
      expiresAtUtc: exp is num
          ? DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true)
          : null,
    );
  } catch (_) {
    return null;
  }
}
