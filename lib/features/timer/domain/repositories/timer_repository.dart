import '../entities/timer_entity.dart';

abstract class TimerRepository {
  // Timer ki stream provide karne ke liye
  Stream<int> getTimerStream(int duration);

  // Agar aap presets local database ya API se lana chahte hain
  Future<List<dynamic>> getTimerPresets();
}