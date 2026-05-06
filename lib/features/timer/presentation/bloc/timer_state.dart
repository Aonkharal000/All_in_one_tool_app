import '../../domain/entities/timer_entity.dart';

abstract class TimerState {
  final int duration;
  // Presets ki list yahan add kar di taakay har state mein available ho
  final List<TimerPresetEntity> presets;

  TimerState(this.duration, {this.presets = const []});
}

class TimerInitial extends TimerState {
  TimerInitial(super.duration, {super.presets});
}

// Jab presets fetch ho rahay hon (Data layer se)
class TimerPresetsLoading extends TimerState {
  TimerPresetsLoading() : super(0);
}

class TimerRunInProgress extends TimerState {
  TimerRunInProgress(super.duration, {super.presets});
}

class TimerRunPause extends TimerState {
  TimerRunPause(super.duration, {super.presets});
}

class TimerRunComplete extends TimerState {
  TimerRunComplete({super.presets}) : super(0);
}