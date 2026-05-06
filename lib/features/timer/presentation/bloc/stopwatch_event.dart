abstract class StopwatchEvent {
  const StopwatchEvent();
}

class StopwatchStarted extends StopwatchEvent {
  // Jab hum + button se custom time set karke start karenge
  final int initialDuration;
  const StopwatchStarted({this.initialDuration = 0});
}

class StopwatchPaused extends StopwatchEvent {}

class StopwatchResumed extends StopwatchEvent {}

class StopwatchReset extends StopwatchEvent {}

// Ticker se har second jo update aata hai
class StopwatchTicked extends StopwatchEvent {
  final int duration;
  const StopwatchTicked({required this.duration});
}

// Naya Event: Agar aap stopwatch mein Laps record karna chahte hain
class StopwatchLapAdded extends StopwatchEvent {}