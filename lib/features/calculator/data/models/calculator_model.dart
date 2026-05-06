class CalculatorModel {
  final String equation;
  final String result;
  final bool isScientific;
  final DateTime? timestamp;

  CalculatorModel({
    required this.equation,
    required this.result,
    this.isScientific = false,
    this.timestamp,
  });


  CalculatorModel copyWith({
    String? expression,
    String? result,
    bool? isScientific,
  }) {
    return CalculatorModel(
      equation: expression ?? this.equation,
      result: result ?? this.result,
      isScientific: isScientific ?? this.isScientific,
      timestamp: DateTime.now(),
    );
  }


  factory CalculatorModel.initial() {
    return CalculatorModel(
      equation: "",
      result: "0",
      isScientific: false,
      timestamp: DateTime.now(),
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'expression': equation,
      'result': result,
      'isScientific': isScientific,
      'timestamp': timestamp?.toIso8601String(),
    };
  }
}