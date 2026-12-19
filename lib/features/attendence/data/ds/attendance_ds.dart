import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_constant.dart';
import '../../../../core/network/dio_helper.dart';
import '../../../../core/network/error_message.dart';
import '../../domain/entities/attendance_proof.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/challenge.dart';

abstract class AttendanceDs {
  Future<List<AttendanceRecord>> getMyAttendance();

  Future<Challenge> getChallenge();

  Future<void> checkIn({
    required AttendanceProof proof,
    required double latitude,
    required double longitude,
  });

  Future<void> checkOut({
    required AttendanceProof proof,
    required double latitude,
    required double longitude,
  });

  // abstract class AttendanceDs
  Future<List<AttendanceRecord>> getMyAttendances({String? from, String? to});
}

class AttendanceDsImpl implements AttendanceDs {
  @override
  Future<List<AttendanceRecord>> getMyAttendance() async {
    try {
      final response = await DioHelper.get(
        path: ApiConstant.myAttendance,
        withAuth: true,
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e, st) {
      debugPrint('getMyAttendance error: $e\n$st');
      throw ServerException();
    }
  }

  @override
  Future<Challenge> getChallenge() async {
    try {
      final response = await DioHelper.post(
        path: ApiConstant.attendanceChallenge,
        data: <String, dynamic>{},
        withAuth: true,
      );

      if (response.statusCode == 200) {
        return Challenge.fromJson(response.data as Map<String, dynamic>);
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e, st) {
      debugPrint('getChallenge error: $e\n$st');
      throw ServerException();
    }
  }

  @override
  Future<void> checkIn({
    required AttendanceProof proof,
    required double latitude,
    required double longitude,
  }) => _send(ApiConstant.checkIn, proof, latitude, longitude);

  @override
  Future<void> checkOut({
    required AttendanceProof proof,
    required double latitude,
    required double longitude,
  }) => _send(ApiConstant.checkOut, proof, latitude, longitude);

  Future<void> _send(
    String path,
    AttendanceProof proof,
    double latitude,
    double longitude,
  ) async {
    try {
      final response = await DioHelper.post(
        path: path,
        data: {
          'nonce': proof.nonce,
          'signature': proof.signature,
          'latitude': latitude,
          'longitude': longitude,
        },
        withAuth: true,
      );

      final code = response.statusCode ?? 0;
      if (code >= 200 && code < 300) return;
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e, st) {
      debugPrint('$path error: $e\n$st');
      throw ServerException();
    }
  }

  @override
  Future<List<AttendanceRecord>> getMyAttendances({
    String? from,
    String? to,
  }) async {
    try {
      final response = await DioHelper.get(
        path: ApiConstant.myAttendance,
        query: {if (from != null) 'from': from, if (to != null) 'to': to},
        withAuth: true,
      );

      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e, st) {
      debugPrint('getMyAttendance error: $e\n$st');
      throw ServerException();
    }
  }
}
