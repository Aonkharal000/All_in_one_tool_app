abstract class CalculatorEvent {}

/// Triggered when any button on the calculator is pressed
class CalculatorButtonPressed extends CalculatorEvent {
  final String buttonText;
  CalculatorButtonPressed(this.buttonText);
}

/// Triggered when switching between Basic and Scientific modes
class ToggleModeEvent extends CalculatorEvent {}

/// NEW: Triggered when the user taps on the equation to move the cursor
/// or when the cursor needs to be synced from the UI
class UpdateCursorPosition extends CalculatorEvent {
  final int newPosition;

  UpdateCursorPosition(this.newPosition);
}