import 'package:equatable/equatable.dart';

abstract class FlashlightEvent extends Equatable {
  const FlashlightEvent();

  @override
  List<Object?> get props => [];
}

/// Flashlight ko ON/OFF karne ke liye
class ToggleFlashlightEvent extends FlashlightEvent {
  const ToggleFlashlightEvent();
}

/// Blinking/Strobe mode toggle karne ke liye
class ToggleBlinkEvent extends FlashlightEvent {
  const ToggleBlinkEvent();
}

/// Flash ki brightness change karne ke liye (1, 2, 3)
class ChangeIntensityEvent extends FlashlightEvent {
  final int intensity;

  const ChangeIntensityEvent(this.intensity);

  @override
  List<Object?> get props => [intensity];
}

/// Front aur Back camera ke darmiyan switch karne ke liye
/// Is event ke handler mein hardware availability check hona lazmi hai
class ToggleCameraSideEvent extends FlashlightEvent {
  const ToggleCameraSideEvent();
}

/// Jab Blink mode chal raha ho to state update karne ke liye
class UpdateBlinkStatus extends FlashlightEvent {
  final bool isOn;
  const UpdateBlinkStatus(this.isOn);

  @override
  List<Object?> get props => [isOn];
}

/// Naya Event: Jab app start ho ya side change ho, check karne ke liye ke
/// us side par physical LED mojood hai ya nahi.
class CheckFlashAvailability extends FlashlightEvent {
  const CheckFlashAvailability();
}

/// Naya Event: Hardware detection ke result ko State mein save karne ke liye
class UpdateHardwareStatus extends FlashlightEvent {
  final bool hasHardware;
  final String? error;

  const UpdateHardwareStatus({required this.hasHardware, this.error});

  @override
  List<Object?> get props => [hasHardware, error];
}