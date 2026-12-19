import '../../../../core/error/app_exception.dart';
import '../../domain/entities/attendance_proof.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/repository/attendance_repository.dart';
import '../ds/attendance_ds.dart';
import '../ds/attendance_signer_ds.dart';
import '../ds/location_ds.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceDs _remote;
  final AttendanceSignerDs _signer;
  final LocationDs _location;

  const AttendanceRepositoryImpl(this._remote, this._signer, this._location);

  @override
  Future<List<AttendanceRecord>> getMyAttendance() => _remote.getMyAttendance();

  @override
  Future<void> checkIn() => _record(_remote.checkIn);

  @override
  Future<void> checkOut() => _record(_remote.checkOut);

  Future<void> _record(
    Future<void> Function({
      required AttendanceProof proof,
      required double latitude,
      required double longitude,
    })
    send,
  ) async {
    final location = await _location.getCurrent();
    final challenge = await _remote.getChallenge();
    final signature = await _signer.sign(challenge.nonce);

    if (!DateTime.now().toUtc().isBefore(challenge.expiresAtUtc)) {
      throw ServerException('The code expired, please try again');
    }

    await send(
      proof: AttendanceProof(nonce: challenge.nonce, signature: signature),
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }

  @override
  Future<List<AttendanceRecord>> getMyAttendances({String? from, String? to}) =>
      _remote.getMyAttendances(from: from, to: to);
}
