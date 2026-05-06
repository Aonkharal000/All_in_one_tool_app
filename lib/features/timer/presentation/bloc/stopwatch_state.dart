abstract class StopwatchState {
  final int duration;
  const StopwatchState(this.duration);
}

class StopwatchInitial extends StopwatchState {
  const StopwatchInitial() : super(0);
}

class StopwatchRunInProgress extends StopwatchState {
  const StopwatchRunInProgress(super.duration);
}

class StopwatchRunPause extends StopwatchState {
  const StopwatchRunPause(super.duration);
}