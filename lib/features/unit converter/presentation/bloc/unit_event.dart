import 'package:equatable/equatable.dart';

abstract class UnitEvent extends Equatable {
  const UnitEvent();

  @override
  List<Object?> get props => [];
}

/// 1. Jab custom keypad se koi number (0-9) ya dot (.) tap ho
class NumberPressed extends UnitEvent {
  final String value;
  const NumberPressed(this.value);

  @override
  List<Object?> get props => [value];
}

/// 2. Custom Keypad ke liye 'Backspace' event
class DeletePressed extends UnitEvent {
  const DeletePressed();
}

/// 3. Agar kabhi TextField se direct value change karni ho
class UnitValueChanged extends UnitEvent {
  final String newValue;
  const UnitValueChanged(this.newValue);

  @override
  List<Object?> get props => [newValue];
}

/// 4. Category badalne ke liye (e.g., Length to Weight)
class CategoryChanged extends UnitEvent {
  final String newCategory;
  const CategoryChanged(this.newCategory);

  @override
  List<Object?> get props => [newCategory];
}

/// 5. 'From' unit dropdown badalne ke liye
class FromUnitChanged extends UnitEvent {
  final String newUnit;
  const FromUnitChanged(this.newUnit);

  @override
  List<Object?> get props => [newUnit];
}

/// 6. 'To' unit dropdown badalne ke liye
class ToUnitChanged extends UnitEvent {
  final String newUnit;
  const ToUnitChanged(this.newUnit);

  @override
  List<Object?> get props => [newUnit];
}

/// 7. Units ko aapas mein swap karne ke liye
class UnitsSwapped extends UnitEvent {
  const UnitsSwapped();
}

/// 8. Custom Keypad ko show/hide karne ke liye
class ToggleKeypad extends UnitEvent {
  final bool isVisible;
  const ToggleKeypad(this.isVisible);

  @override
  List<Object?> get props => [isVisible];
}

/// 9. Cursor position track karne ke liye
class CursorPositionChanged extends UnitEvent {
  final int newOffset;
  const CursorPositionChanged(this.newOffset);

  @override
  List<Object?> get props => [newOffset];
}