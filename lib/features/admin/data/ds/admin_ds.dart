import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:staff_track/features/admin/domain/entities/daily_attendance.dart';
import 'package:staff_track/features/admin/domain/entities/work_settings.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_constant.dart';
import '../../../../core/network/dio_helper.dart';
import '../../../../core/network/error_message.dart';
import '../models/admin_employee_model.dart';

abstract class AdminDs {
  Future<List<AdminEmployeeModel>> getEmployees();

  Future<AdminEmployeeModel> addEmployee({
    required String employeeNumber,
    required String name,
    required String password,
    required String role,
  });

  Future<AdminEmployeeModel> updateEmployee({
    required int id,
    required String name,
    required bool isActive,
    required String role,
  });

  Future<String> resetEmployee({required int id, String? newPassword});

  Future<DailyAttendance> getDailyAttendance({String? date});

  Future<WorkSettings> getSettings();

  Future<void> updateSettings(WorkSettings settings);
}

class AdminDsImpl implements AdminDs {
  @override
  Future<List<AdminEmployeeModel>> getEmployees() =>
      _guard('getEmployees', () async {
        final response = await DioHelper.get(
          path: ApiConstant.adminEmployees,
          withAuth: true,
        );
        _check(response);
        return (response.data as List)
            .map((e) => AdminEmployeeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      });

  @override
  Future<AdminEmployeeModel> addEmployee({
    required String employeeNumber,
    required String name,
    required String password,
    required String role,
  }) => _guard('addEmployee', () async {
    final response = await DioHelper.post(
      path: ApiConstant.adminEmployees,
      data: {
        'employeeNumber': employeeNumber,
        'name': name,
        'password': password,
        'role': role,
      },
      withAuth: true,
    );
    _check(response);
    return AdminEmployeeModel.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<AdminEmployeeModel> updateEmployee({
    required int id,
    required String name,
    required bool isActive,
    required String role,
  }) => _guard('updateEmployee', () async {
    final response = await DioHelper.put(
      path: ApiConstant.adminEmployeeById(id),
      data: {'name': name, 'isActive': isActive, 'role': role},
      withAuth: true,
    );
    _check(response);
    return AdminEmployeeModel.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<String> resetEmployee({required int id, String? newPassword}) =>
      _guard('resetEmployee', () async {
        final response = await DioHelper.post(
          path: ApiConstant.adminResetEmployee(id),
          data: <String, dynamic>{
            if (newPassword != null && newPassword.isNotEmpty)
              'newPassword': newPassword,
          },
          withAuth: true,
        );
        _check(response);

        final password = (response.data as Map)['temporaryPassword'];
        if (password is! String || password.isEmpty) {
          throw ServerException('The server did not return a password');
        }
        return password;
      });

  void _check(Response response) {
    final code = response.statusCode ?? 0;
    if (code < 200 || code >= 300) {
      throw ServerException(messageFromResponse(response));
    }
  }

  Future<T> _guard<T>(String name, Future<T> Function() action) async {
    try {
      return await action();
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e, st) {
      debugPrint('$name error: $e\n$st');
      throw ServerException();
    }
  }

  @override
  Future<DailyAttendance> getDailyAttendance({String? date}) =>
      _guard('getDailyAttendance', () async {
        final response = await DioHelper.get(
          path: ApiConstant.adminAttendance,
          query: {if (date != null) 'date': date},
          withAuth: true,
        );
        _check(response);
        return DailyAttendance.fromJson(response.data as Map<String, dynamic>);
      });

  @override
  Future<WorkSettings> getSettings() => _guard('getSettings', () async {
    final response = await DioHelper.get(
      path: ApiConstant.adminSettings,
      withAuth: true,
    );
    _check(response);
    return WorkSettings.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<void> updateSettings(WorkSettings settings) =>
      _guard('updateSettings', () async {
        final response = await DioHelper.put(
          path: ApiConstant.adminSettings,
          data: settings.toJson(),
          withAuth: true,
        );
        _check(response);
      });
}
