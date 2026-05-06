import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/password_model.dart';
import '../../domain/usecases/generate_password_usecase.dart';
import 'password_event.dart';
import 'password_state.dart';

class PasswordBloc extends Bloc<PasswordEvent, PasswordState> {
  final GeneratePasswordUsecase generatePasswordUsecase;

  PasswordBloc({required this.generatePasswordUsecase}) : super(PasswordState.initial()) {
    on<GenerateNewPasswordRequested>(_onGenerateRequested);
    on<PasswordSettingsChanged>(_onSettingsChanged);
  }

  void _onGenerateRequested(
      GenerateNewPasswordRequested event, Emitter<PasswordState> emit) {
    // Generate using current state settings
    final newPassword = generatePasswordUsecase.execute(state.settings);

    // Update state with new password and calculate strength
    emit(_calculateStrength(state.copyWith(generatedPassword: newPassword)));
  }

  void _onSettingsChanged(
      PasswordSettingsChanged event, Emitter<PasswordState> emit) {
    // 1. Get the new settings from the event
    final updatedSettings = event.newSettings;

    // 2. Generate a new password immediately for a responsive feel
    final newPassword = generatePasswordUsecase.execute(updatedSettings);

    // 3. Emit updated settings, the new password, and recalculate strength
    emit(_calculateStrength(state.copyWith(
      settings: updatedSettings,
      generatedPassword: newPassword,
    )));
  }

  PasswordState _calculateStrength(PasswordState currentState) {
    final settings = currentState.settings;
    int complexityScore = 0;

    if (settings.includeUppercase) complexityScore++;
    if (settings.includeLowercase) complexityScore++;
    if (settings.includeNumbers) complexityScore++;
    if (settings.includeSymbols) complexityScore++;

    double progress;
    String text;

    // Logic: Themed passwords (Animals, Cars) are generally considered secure/fair
    bool isThemed = settings.selectedTheme != "Random";

    if (isThemed) {
      progress = 0.85;
      text = "SECURE THEME";
    } else if (settings.length < 8) {
      progress = 0.2;
      text = "WEAK";
    } else if (settings.length >= 14 && complexityScore >= 3) {
      progress = 1.0;
      text = "VERY STRONG";
    } else if (settings.length >= 10 && complexityScore >= 2) {
      progress = 0.7;
      text = "STRONG";
    } else {
      progress = 0.4;
      text = "FAIR";
    }

    return currentState.copyWith(
      strengthText: text,
      strengthProgress: progress,
    );
  }
}