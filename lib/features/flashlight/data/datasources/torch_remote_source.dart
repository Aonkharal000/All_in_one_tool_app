import 'package:torch_light/torch_light.dart';

abstract class TorchRemoteSource {
  Future<void> toggleTorch(bool isEnable);
  Future<bool> isTorchAvailable();
}

class TorchRemoteSourceImpl implements TorchRemoteSource {
  @override
  Future<bool> isTorchAvailable() async => await TorchLight.isTorchAvailable();

  @override
  Future<void> toggleTorch(bool isEnable) async {
    try {
      if (isEnable) {
        await TorchLight.enableTorch();
      } else {
        await TorchLight.disableTorch();
      }
    } catch (e) {
      throw Exception("Hardware failure: Flashlight toggle failed");
    }
  }
}