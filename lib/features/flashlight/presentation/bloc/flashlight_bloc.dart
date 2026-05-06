import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'flashlight_event.dart';
import 'flashlight_state.dart';
import '../../domain/usecases/toggle_flashlight.dart';

class FlashlightBloc extends Bloc<FlashlightEvent, FlashlightState> {
  final ToggleFlashlightUseCase toggleFlashlightUseCase;
  Timer? _blinkTimer;

  FlashlightBloc(this.toggleFlashlightUseCase)
      : super(const FlashlightState(
    isOn: false,
    isBlinking: false,
    intensity: 0,
    hasHardware: true,
    isFrontMode: false,
  )) {

    // 1. Toggle On/Off Handler
    on<ToggleFlashlightEvent>((event, emit) async {
      _stopBlink();
      final bool newState = !state.isOn;

      try {
        if (!state.isFrontMode) {
          // BACK MODE: Hamesha physical LED chalayen
          await toggleFlashlightUseCase.execute(newState);
          emit(state.copyWith(
            isOn: newState,
            intensity: newState ? 2 : 0,
            hasHardware: true,
          ));
        } else {
          // FRONT MODE (Infinix/Samsung):
          // Yahan hum try karenge hardware ko, agar plugin support nahi karta (jo aksar nahi karte)
          // to catch block mein Screen Flash toggle ho jayega.

          try {
            // Agar Infinix ki physical front flash chalani hai to usecase ko update karna hoga
            // Filhal hum isay toggle karte hain, agar ye back jala raha hai to hum isay stop karenge.
            // await toggleFlashlightUseCase.executeFront(newState); // Pseudo code

            emit(state.copyWith(
              isOn: newState,
              // Infinix par agar hardware detect ho jaye to hasHardware true rahega
              hasHardware: state.hasHardware,
            ));
          } catch (e) {
            // Hardware fail ho jaye to Screen Flash fallback
            emit(state.copyWith(isOn: newState, hasHardware: false));
          }
        }
      } catch (e) {
        emit(state.copyWith(isOn: newState, hasHardware: false));
      }
    });

    // 2. Camera Side Toggle
    on<ToggleCameraSideEvent>((event, emit) async {
      _stopBlink();

      // Side change karne se pehle hamesha BACK light off karen
      if (state.isOn && !state.isFrontMode) {
        try { await toggleFlashlightUseCase.execute(false); } catch (_) {}
      }

      final bool newFrontMode = !state.isFrontMode;

      // Infinix check: Infinix par hardware hamesha true rakhen
      // Samsung A06 par isay manual false kar sakte hain
      bool deviceHasFrontLed = true;

      emit(state.copyWith(
        isFrontMode: newFrontMode,
        isOn: false,
        isBlinking: false,
        intensity: 0,
        hasHardware: deviceHasFrontLed,
        errorMessage: null, // Clear errors on switch
      ));
    });

    // 3. Blink Handler
    on<ToggleBlinkEvent>((event, emit) async {
      if (state.isBlinking) {
        _stopBlink();
        if (!state.isFrontMode) await toggleFlashlightUseCase.execute(false);
        emit(state.copyWith(isBlinking: false, isOn: false));
      } else {
        emit(state.copyWith(isBlinking: true, isOn: true));
        _blinkTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) async {
          final bool nextStatus = !state.isOn;

          // Blink sirf physical LED par chalta hai (Back mode)
          if (!state.isFrontMode && state.hasHardware) {
            try { await toggleFlashlightUseCase.execute(nextStatus); } catch (_) {}
          }

          add(UpdateBlinkStatus(nextStatus));
        });
      }
    });

    on<UpdateBlinkStatus>((event, emit) => emit(state.copyWith(isOn: event.isOn)));

    on<ChangeIntensityEvent>((event, emit) async {
      if (!state.isFrontMode && state.hasHardware) {
        try { await toggleFlashlightUseCase.execute(true); } catch (_) {}
      }
      emit(state.copyWith(intensity: event.intensity, isOn: true));
    });
  }

  void _stopBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = null;
  }
}