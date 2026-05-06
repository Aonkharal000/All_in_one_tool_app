import 'package:equatable/equatable.dart';

class UnitState extends Equatable {
  final String category;
  final String fromUnit;
  final String toUnit;
  final String inputValue;
  final String outputValue;
  final bool isKeypadVisible; // Keypad control
  final int cursorOffset;     // Cursor position track karne ke liye

  const UnitState({
    required this.category,
    required this.fromUnit,
    required this.toUnit,
    required this.inputValue,
    required this.outputValue,
    required this.isKeypadVisible,
    required this.cursorOffset, // Naya field
  });

  factory UnitState.initial() => const UnitState(
    category: 'Length',
    fromUnit: 'Meters',
    toUnit: 'Kilometers',
    inputValue: '',
    outputValue: '0',
    isKeypadVisible: false, // Default hidden
    cursorOffset: 0,
  );

  UnitState copyWith({
    String? category,
    String? fromUnit,
    String? toUnit,
    String? inputValue,
    String? outputValue,
    bool? isKeypadVisible,
    int? cursorOffset,
  }) {
    return UnitState(
      category: category ?? this.category,
      fromUnit: fromUnit ?? this.fromUnit,
      toUnit: toUnit ?? this.toUnit,
      inputValue: inputValue ?? this.inputValue,
      outputValue: outputValue ?? this.outputValue,
      isKeypadVisible: isKeypadVisible ?? this.isKeypadVisible,
      cursorOffset: cursorOffset ?? this.cursorOffset,
    );
  }

  @override
  List<Object?> get props => [
    category,
    fromUnit,
    toUnit,
    inputValue,
    outputValue,
    isKeypadVisible,
    cursorOffset
  ];
}