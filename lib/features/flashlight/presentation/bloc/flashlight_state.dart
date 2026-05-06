import 'package:equatable/equatable.dart';

class FlashlightState extends Equatable {
  final bool isOn;
  final bool isBlinking;
  final int intensity;
  final bool isFrontMode;

  // Naye Flags:
  final bool hasHardware;      // Kya side (front/back) par physical LED hai?
  final bool isChecking;       // Kya abhi sensor check ho raha hai?
  final String? errorMessage;

  const FlashlightState({
    this.isOn = false,
    this.isBlinking = false,
    this.intensity = 0,
    this.isFrontMode = false,
    this.hasHardware = true, // Default true rakha hai
    this.isChecking = false,
    this.errorMessage,
  });

  FlashlightState copyWith({
    bool? isOn,
    bool? isBlinking,
    int? intensity,
    bool? isFrontMode,
    bool? hasHardware,
    bool? isChecking,
    String? errorMessage,
  }) {
    return FlashlightState(
      isOn: isOn ?? this.isOn,
      isBlinking: isBlinking ?? this.isBlinking,
      intensity: intensity ?? this.intensity,
      isFrontMode: isFrontMode ?? this.isFrontMode,
      hasHardware: hasHardware ?? this.hasHardware,
      isChecking: isChecking ?? this.isChecking,
      // Note: Error message ko explicitly handle karna hota hai
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isOn,
    isBlinking,
    intensity,
    isFrontMode,
    hasHardware,
    isChecking,
    errorMessage,
  ];
}