import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_constant.dart';
import '../../../../core/network/dio_helper.dart';
import '../../../../core/network/error_message.dart';

abstract class DeviceDs {
  Future<void> register(String publicKey);
}

class DeviceDsImpl implements DeviceDs {
  @override
  Future<void> register(String publicKey) async {
    try {
      final response = await DioHelper.post(
        path: ApiConstant.registerDevice,
        data: {'publicKey': publicKey},
        withAuth: true,
      );

      final code = response.statusCode ?? 0;
      if (code >= 200 && code < 300) return;
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('registerDevice error: $e');
      throw ServerException();
    }
  }
}
