import '../../domain/repository/device_repository.dart';
import '../ds/device_ds.dart';
import '../ds/device_key_ds.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final DeviceDs _remote;
  final DeviceKeyDs _keys;
  const DeviceRepositoryImpl(this._remote, this._keys);

  @override
  Future<void> registerDevice() async {
    final publicKey = await _keys.getOrCreatePublicKey();
    await _remote.register(publicKey);
  }
}
