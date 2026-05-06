import '../repositories/flashlight_repository.dart';

class ToggleFlashlightUseCase {
  final FlashlightRepository repository;

  ToggleFlashlightUseCase(this.repository);

  /// 1. Standard Execute method
  /// [status] - On/Off switch for the back flashlight
  Future<void> execute(bool status) async {
    try {
      return await repository.toggleFlashlight(status);
    } catch (e) {
      // Hardware error ya permissions ka masla ho sakta hai
      throw Exception("Flashlight hardware error: ${e.toString()}");
    }
  }

  /// 2. Callable method (UseCase ko function ki tarah call karne ke liye)
  Future<void> call(bool status) async {
    return await execute(status);
  }

  /// 3. Simple Blink Logic
  Future<void> blinkOnce(int durationMs) async {
    try {
      await execute(true);
      await Future.delayed(Duration(milliseconds: durationMs));
      await execute(false);
    } catch (e) {
      rethrow;
    }
  }
}