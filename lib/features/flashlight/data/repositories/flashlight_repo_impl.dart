import '../../domain/repositories/flashlight_repository.dart';
import '../datasources/torch_remote_source.dart';

class FlashlightRepoImpl implements FlashlightRepository {
  final TorchRemoteSource remoteSource;

  FlashlightRepoImpl(this.remoteSource);

  @override
  Future<void> toggleFlashlight(bool status) async {
    return await remoteSource.toggleTorch(status);
  }

  @override
  Future<bool> isAvailable() async {
    return await remoteSource.isTorchAvailable();
  }
}