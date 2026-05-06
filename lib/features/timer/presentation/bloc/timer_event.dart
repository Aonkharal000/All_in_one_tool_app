import 'package:equatable/equatable.dart';

abstract class TimerEvent extends Equatable {
  const TimerEvent();

  @override
  List<Object> get props => [];
}

/// Jab user timer shuru kare (custom duration ya preset ke baad)
class TimerStarted extends TimerEvent {
  final int duration;
  const TimerStarted({required this.duration});

  @override
  List<Object> get props => [duration];
}

/// [NEW EVENT] - Jab user "Saved Sessions" mein se kisi preset par click kare.
/// Ye event timer ko us duration par set kar dega (lekin start nahi karega).
class TimerPresetSelected extends TimerEvent {
  final int duration;
  const TimerPresetSelected({required this.duration});

  @override
  List<Object> get props => [duration];
}

class TimerPaused extends TimerEvent {
  const TimerPaused();
}

class TimerResumed extends TimerEvent {
  const TimerResumed();
}

class TimerReset extends TimerEvent {
  const TimerReset();
}

class TimerTicked extends TimerEvent {
  final int duration;
  const TimerTicked({required this.duration});

  @override
  List<Object> get props => [duration];
}

class TimerDurationChanged extends TimerEvent {
  final int duration;
  const TimerDurationChanged({required this.duration});

  @override
  List<Object> get props => [duration];
}