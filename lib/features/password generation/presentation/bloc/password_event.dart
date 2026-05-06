import 'package:equatable/equatable.dart';
import '../../data/models/password_model.dart';
import '../../domain/entities/password_settings.dart';

abstract class PasswordEvent extends Equatable {
  const PasswordEvent();

  @override
  List<Object?> get props => [];
}

/// 1. Jab user "Generate Password" button par click kare
/// Is event ke handler mein actual generation ka logic hoga.
class GenerateNewPasswordRequested extends PasswordEvent {
  const GenerateNewPasswordRequested();
}

/// 2. Jab user Slider move kare ya Switch toggle kare
/// Is event ke handler mein sirf settings update hogi, password generate NAHI hoga.
class PasswordSettingsChanged extends PasswordEvent {
  final PasswordSettings newSettings;

  const PasswordSettingsChanged(this.newSettings);

  @override
  List<Object?> get props => [newSettings];
}