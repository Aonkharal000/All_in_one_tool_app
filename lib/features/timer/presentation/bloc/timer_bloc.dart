import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../domain/usecases/get_timer_stream.dart'; // Isay aap comment ya remove kar sakte hain
import 'timer_event.dart';
import 'timer_state.dart';
import 'ticker.dart'; // Naya Ticker import

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  // Purane usecase ki jagah Ticker use hoga
  final Ticker _ticker;
  StreamSubscription<int>? _tickerSubscription;

  static const int _defaultDuration = 0;

  // Constructor update kiya gaya hai taake Ticker receive kare
  TimerBloc({required Ticker ticker})
      : _ticker = ticker,
        super( TimerInitial(_defaultDuration)) {
    on<TimerStarted>(_onStarted);
    on<TimerPaused>(_onPaused);
    on<TimerResumed>(_onResumed);
    on<TimerReset>(_onReset);
    on<TimerTicked>(_onTicked);
    on<TimerPresetSelected>(_onPresetSelected);
    on<TimerDurationChanged>(_onDurationChanged);
  }

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }

  void _onPresetSelected(TimerPresetSelected event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    emit(TimerInitial(event.duration));
  }

  void _onDurationChanged(TimerDurationChanged event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    emit(TimerInitial(event.duration));
  }

  void _onStarted(TimerStarted event, Emitter<TimerState> emit) {
    emit(TimerRunInProgress(event.duration));

    _tickerSubscription?.cancel();

    // Ticker logic: Ye tick(ticks: n) function duration ko 1-1 karke kam karega
    // Note: Timer ke liye ticker logic 'ticks - x - 1' hota hai (Count Down)
    _tickerSubscription = _ticker
        .tick(ticks: event.duration)
        .listen((duration) => add(TimerTicked(duration: duration)));
  }

  void _onTicked(TimerTicked event, Emitter<TimerState> emit) {
    // Agar duration 0 se zyada hai toh progress dikhao, warna complete
    if (event.duration >= 0) {
      emit(TimerRunInProgress(event.duration));
      if (event.duration == 0) {
        _tickerSubscription?.cancel();
        emit( TimerRunComplete());
      }
    }
  }

  void _onPaused(TimerPaused event, Emitter<TimerState> emit) {
    if (state is TimerRunInProgress) {
      _tickerSubscription?.pause();
      emit(TimerRunPause(state.duration));
    }
  }

  void _onResumed(TimerResumed event, Emitter<TimerState> emit) {
    if (state is TimerRunPause) {
      _tickerSubscription?.resume();
      emit(TimerRunInProgress(state.duration));
    }
  }

  void _onReset(TimerReset event, Emitter<TimerState> emit) {
    _tickerSubscription?.cancel();
    emit( TimerInitial(_defaultDuration));
  }
}