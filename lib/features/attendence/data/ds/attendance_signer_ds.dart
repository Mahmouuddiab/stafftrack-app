import 'package:biometric_signature/biometric_signature.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/app_exception.dart';
import '../../../device/data/ds/device_key_ds.dart';

abstract class AttendanceSignerDs {
  Future<String> sign(String nonce);
}

class AttendanceSignerDsImpl implements AttendanceSignerDs {
  final _biometric = BiometricSignature();

  @override
  Future<String> sign(String nonce) async {
    try {
      final result = await _biometric.createSignature(
        payload: nonce,
        keyAlias: DeviceKeyDsImpl.keyAlias,
        signatureFormat: SignatureFormat.base64,
        keyFormat: KeyFormat.base64,
        promptMessage: 'Confirm your fingerprint',
      );

      final signature = result.signature?.replaceAll(RegExp(r'\s'), '');
      if (result.code == BiometricError.success &&
          signature != null &&
          signature.isNotEmpty) {
        return signature;
      }

      debugPrint('createSignature failed: ${result.code} - ${result.error}');
      throw ServerException(
        result.code == BiometricError.userCanceled
            ? 'Fingerprint was canceled'
            : 'Could not verify your fingerprint, please try again',
      );
    } on ServerException {
      rethrow;
    } catch (e, st) {
      debugPrint('sign error: $e\n$st');
      throw ServerException('Biometrics are not available on this phone');
    }
  }
}