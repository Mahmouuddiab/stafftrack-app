import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_constant.dart';
import '../../../../core/network/dio_helper.dart';
import '../../../../core/network/error_message.dart';
import '../models/auth_session_model.dart';

abstract class AuthDs {
  Future<AuthSessionModel> login({
    required String employeeNumber,
    required String password,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class AuthDsImpl implements AuthDs {
  @override
  Future<AuthSessionModel> login({
    required String employeeNumber,
    required String password,
  }) async {
    try {
      final response = await DioHelper.post(
        path: ApiConstant.login,
        data: {'employeeNumber': employeeNumber, 'password': password},
        withAuth: false,
      );

      if (response.statusCode == 200) {
        final body = response.data as Map<String, dynamic>;
        final data = body['data'] ?? body;
        return AuthSessionModel.fromJson(data as Map<String, dynamic>);
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e, st) {
      _logDio('login', e, st);
      throw ServerException(messageFromDio(e));
    } catch (e, st) {
      _logOther('login', e, st);
      throw ServerException();
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await DioHelper.post(
        path: ApiConstant.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
        withAuth: true,
      );

      final code = response.statusCode ?? 0;
      if (code >= 200 && code < 300) return;
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e, st) {
      _logDio('changePassword', e, st);
      throw ServerException(messageFromDio(e));
    } catch (e, st) {
      _logOther('changePassword', e, st);
      throw ServerException();
    }
  }

  // Never log request data here, it contains passwords
  void _logDio(String method, DioException e, StackTrace st) {
    if (!kDebugMode) return;
    debugPrint('$method DioException');
    debugPrint('type   : ${e.type}');
    debugPrint('url    : ${e.requestOptions.uri}');
    debugPrint('status : ${e.response?.statusCode}');
    debugPrint('error  : ${e.error}');
    debugPrintStack(stackTrace: st);
  }

  void _logOther(String method, Object e, StackTrace st) {
    if (!kDebugMode) return;
    debugPrint('$method error type: ${e.runtimeType}');
    debugPrint('$method error: $e');
    debugPrintStack(stackTrace: st);
  }
}