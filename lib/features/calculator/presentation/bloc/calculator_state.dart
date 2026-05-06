class CalculatorState {
  final String equation;
  final String result;
  final bool isScientific;
  // Cursor ki position track karne ke liye
  final int cursorPosition;

  CalculatorState({
    required this.equation,
    required this.result,
    this.isScientific = false,
    required this.cursorPosition,
  });

  factory CalculatorState.initial() {
    return CalculatorState(
      equation: "",
      result: "0",
      isScientific: false,
      cursorPosition: 0, // Initial position zero par
    );
  }

  CalculatorState copyWith({
    String? equation,
    String? result,
    bool? isScientific,
    int? cursorPosition,
  }) {
    return CalculatorState(
      equation: equation ?? this.equation,
      result: result ?? this.result,
      isScientific: isScientific ?? this.isScientific,
      cursorPosition: cursorPosition ?? this.cursorPosition,
    );
  }
}