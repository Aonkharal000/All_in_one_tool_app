import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_direction_usecase.dart';
import 'compass_event.dart';
import 'compass_state.dart';

class CompassBloc extends Bloc<CompassEvent, CompassState> {
  final GetDirectionUseCase getDirectionUseCase;
  StreamSubscription? _subscription;

  CompassBloc(this.getDirectionUseCase) : super(CompassInitial()) {
    // 1. Compass stream start karne ka handler
    on<StartListeningCompass>(_onStartListening);

    // 2. UI update karne ka handler
    on<UpdateCompassDirection>(_onUpdateDirection);
  }

  Future<void> _onStartListening(
      StartListeningCompass event,
      Emitter<CompassState> emit
      ) async {
    // Purane subscription ko saaf karein
    await _subscription?.cancel();

    // UseCase se stream listen karein
    _subscription = getDirectionUseCase.execute().listen(
          (data) {
        if (data != null) {
          // Stream se data aate hi UI update event trigger karein
          add(UpdateCompassDirection(data.heading ?? 0));
        }
      },
      onError: (error) {
        // Error handling add karna behtar hai
        // emit(CompassError("Compass sensor failed"));
      },
    );
  }

  void _onUpdateDirection(
      UpdateCompassDirection event,
      Emitter<CompassState> emit
      ) {
    // Compass data load karein
    emit(CompassLoaded(
      heading: event.heading,
      cardinal: _getCardinal(event.heading),
    ));
  }

  // Cardinal direction logic (Same as before, which is correct)
  String _getCardinal(double h) {
    if (h >= 337.5 || h < 22.5) return "N";
    if (h >= 22.5 && h < 67.5) return "NE";
    if (h >= 67.5 && h < 112.5) return "E";
    if (h >= 112.5 && h < 157.5) return "SE";
    if (h >= 157.5 && h < 202.5) return "S";
    if (h >= 202.5 && h < 247.5) return "SW";
    if (h >= 247.5 && h < 292.5) return "W";
    return "NW";
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}