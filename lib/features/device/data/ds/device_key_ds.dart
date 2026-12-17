import 'package:biometric_signature/biometric_signature.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/error/app_exception.dart';

abstract class DeviceKeyDs {
  Future<String> getOrCreatePublicKey();
}

class DeviceKeyDsImpl implements DeviceKeyDs {
  static const keyAlias = 'stafftrack_attendance';

  final _biometric = BiometricSignature();

  @override
  Future<String> getOrCreatePublicKey() async {
    try {
      // Reuse the key on retry, in case the server saved it
      // but the response never reached the phone
      final info = await _biometric.getKeyInfo(
        keyAlias: keyAlias,
        checkValidity: true,
        keyFormat: KeyFormat.base64,
      );

      if (info.exists == true &&
          info.isValid != false &&
          info.keyType == KeyType.ecdsaP256 &&
          info.publicKey != null) {
        return _clean(info.publicKey!);
      }

      await _logAvailability();

      final result = await _biometric.createKeys(
        keyAlias: keyAlias,
        keyFormat: KeyFormat.base64,
        promptMessage: 'Confirm your fingerprint to register this phone',
        config: CreateKeysConfig(
          keyTypes: [KeyType.ecdsaP256],
          setInvalidatedByBiometricEnrollment: true,
          useDeviceCredentials: false,
          enforceBiometric: true,
        ),
      );

      final key = result.publicKey;
      if (result.code == BiometricError.success && key != null) {
        return _clean(key);
      }

      debugPrint('createKeys failed: ${result.code} - ${result.error}');
      throw ServerException(_messageFor(result.code));
    } on ServerException {
      rethrow;
    } catch (e, st) {
      debugPrint('getOrCreatePublicKey error: $e\n$st');
      throw ServerException('Could not set up fingerprint. Please try again.');
    }
  }

  /// Debug only. A failure here must never block key creation.
  Future<void> _logAvailability() async {
    if (!kDebugMode) return;
    try {
      final a = await _biometric.biometricAuthAvailable();
      debugPrint(
        'BIO canAuth=${a.canAuthenticate} '
            'enrolled=${a.hasEnrolledBiometrics} '
            'types=${a.availableBiometrics} '
            'reason=${a.reason}',
      );
    } catch (e) {
      debugPrint('BIO availability check failed: $e');
    }
  }

  String _messageFor(BiometricError? code) => switch (code) {
    BiometricError.userCanceled =>
    'Fingerprint confirmation was canceled. Try again.',
    BiometricError.notEnrolled =>
    'Add a fingerprint in your phone settings, then try again.',
    BiometricError.lockedOut =>
    'Too many failed attempts. Wait 30 seconds and try again.',
    BiometricError.lockedOutPermanent =>
    'Fingerprint is locked. Unlock your phone with your PIN, then try again.',
    BiometricError.notAvailable =>
    'Fingerprint is not available right now. Restart the app and try again.',
    _ => 'Fingerprint setup was not completed. Try again.',
  };

  String _clean(String key) => key.replaceAll(RegExp(r'\s'), '');
}