import 'dart:convert';
import 'package:dio/dio.dart';

const String _defaultMessage = 'Server error occurred';

String _extractMessage(dynamic data) {
  if (data is String) {
    try {
      data = jsonDecode(data);
    } catch (_) {
      return _defaultMessage;
    }
  }
  if (data is! Map) return _defaultMessage;

  // Validation errors: {"errors": {"password": ["Too short"]}}
  final errors = data['errors'];
  if (errors is Map) {
    for (final value in errors.values) {
      final first = value is List && value.isNotEmpty ? value.first : value;
      if (first is String && first.trim().isNotEmpty) return first;
    }
  }

  for (final key in ['message', 'detail', 'title']) {
    final value = data[key];
    if (value is String && value.trim().isNotEmpty) return value;
  }

  return _defaultMessage;
}

/// For a DioException (thrown on error status codes)
String messageFromDio(DioException e) {
  if (e.response == null) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
      'Connection timed out, please try again',
      DioExceptionType.connectionError => 'No internet connection',
      _ => _defaultMessage,
    };
  }
  return _extractMessage(e.response?.data);
}

/// For a Response (when DioHelper returns 4xx instead of throwing)
String messageFromResponse(Response response) => _extractMessage(response.data);