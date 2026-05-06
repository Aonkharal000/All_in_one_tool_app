abstract class FlashlightRepository {
  Future<void> toggleFlashlight(bool status);
  Future<bool> isAvailable();
}