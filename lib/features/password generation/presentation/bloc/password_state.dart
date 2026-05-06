import '../../data/models/password_model.dart';
import '../../domain/entities/password_settings.dart';

class PasswordState {
  final String generatedPassword;
  final PasswordSettings settings;
  final String strengthText;
  final double strengthProgress; // 0.0 to 1.0
  final bool isGenerating; // Naya flag: Animation ya loading state ke liye

  PasswordState({
    required this.generatedPassword,
    required this.settings,
    required this.strengthText,
    required this.strengthProgress,
    this.isGenerating = false, // Default false
  });

  // Initial State: Jo app khulne par dikhegi
  factory PasswordState.initial() => PasswordState(
    generatedPassword: "Tap Generate Button", // Screen par shuru mein ye dikhega
    settings: PasswordSettings(
      length: 16,
      includeUppercase: true,
      includeLowercase: true,
      includeNumbers: true,
      includeSymbols: false,
      selectedTheme: "Random",
    ),
    strengthText: "SECURE",
    strengthProgress: 0.1,
    isGenerating: false,
  );

  PasswordState copyWith({
    String? generatedPassword,
    PasswordSettings? settings,
    String? strengthText,
    double? strengthProgress,
    bool? isGenerating,
  }) {
    return PasswordState(
      generatedPassword: generatedPassword ?? this.generatedPassword,
      settings: settings ?? this.settings,
      strengthText: strengthText ?? this.strengthText,
      strengthProgress: strengthProgress ?? this.strengthProgress,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }
}