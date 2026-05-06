import '../../domain/repositories/timer_repository.dart';
import '../datasources/ticker_source.dart'; // Ensure path is correct

class TimerRepoImpl implements TimerRepository {
  final Ticker _ticker;

  TimerRepoImpl({required Ticker ticker}) : _ticker = ticker;

  @override
  Stream<int> getTimerStream(int duration) {
    // Ticker source se stream return karna jo countdown ya stopwatch handle karegi
    return _ticker.tick(ticks: duration);
  }

  @override
  Future<List<int>> getTimerPresets() async {
    // Yahan humne Timer Screen ke liye standard presets add kar diye hain
    // Inhe aap screen par UI mein chips ya buttons ki surat mein dikha sakte hain
    return [
      60,    // 1 Minute
      300,   // 5 Minutes
      600,   // 10 Minutes
      900,   // 15 Minutes
      1500,  // 25 Minutes (Pomodoro)
      1800,  // 30 Minutes
      3600,  // 1 Hour
    ];
  }
}