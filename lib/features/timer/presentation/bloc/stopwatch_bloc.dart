import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'stopwatch_event.dart';
import 'stopwatch_state.dart';
import 'ticker.dart';

class StopwatchBloc extends Bloc<StopwatchEvent, StopwatchState> {
  final Ticker _ticker;
  StreamSubscription<int>? _tickerSubscription;

  StopwatchBloc({required Ticker ticker})
      : _ticker = ticker,
        super(const StopwatchInitial()) {
    on<StopwatchStarted>(_onStarted);
    on<StopwatchPaused>(_onPaused);
    on<StopwatchResumed>(_onResumed);
    on<StopwatchReset>(_onReset);
    on<StopwatchTicked>(_onTicked);
  }

  void _onStarted(StopwatchStarted event, Emitter<StopwatchState> emit) {
    // 1. Check karein ke initial duration kya hai (custom set time ya current state)
    final int startDuration = event.initialDuration > 0 ? event.initialDuration : state.duration;

    // 2. State update karein taake UI foran change ho
    emit(StopwatchRunInProgress(startDuration));

    // 3. Purana subscription cancel karein
    _tickerSubscription?.cancel();

    // 4. Stream.periodic ka use karein jo kabhi nahi rukta
    // Ye har 1 second baad 'tick' generate karega jo hum startDuration mein add karenge
    _tickerSubscription = Stream.periodic(const Duration(seconds: 1), (x) => x + 1)
        .listen((tick) {
      add(StopwatchTicked(duration: startDuration + tick));
    });
  }

  void _onTicked(StopwatchTicked event, Emitter<StopwatchState> emit) {
    // Har tick par state update karein
    emit(StopwatchRunInProgress(event.duration));
  }

  void _onPaused(StopwatchPaused event, Emitter<StopwatchState> emit) {
    if (state is StopwatchRunInProgress) {
      _tickerSubscription?.pause();
      emit(StopwatchRunPause(state.duration));
    }
  }

  void _onResumed(StopwatchResumed event, Emitter<StopwatchState> emit) {
    if (state is StopwatchRunPause) {
      _tickerSubscription?.resume();
      emit(StopwatchRunInProgress(state.duration));
    }
  }

  void _onReset(StopwatchReset event, Emitter<StopwatchState> emit) {
    _tickerSubscription?.cancel();
    emit(const StopwatchInitial());
  }

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    return super.close();
  }
}