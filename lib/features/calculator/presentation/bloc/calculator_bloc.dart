import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:math_expressions/math_expressions.dart';
import 'calculator_event.dart';
import 'calculator_state.dart';

class CalculatorBloc extends Bloc<CalculatorEvent, CalculatorState> {
  CalculatorBloc() : super(CalculatorState.initial()) {

    // 1. Mode Toggle
    on<ToggleModeEvent>((event, emit) {
      emit(state.copyWith(isScientific: !state.isScientific));
    });

    // 2. Update Cursor Position (Jab user TextField par tap kare)
    on<UpdateCursorPosition>((event, emit) {
      emit(state.copyWith(cursorPosition: event.newPosition));
    });

    // 3. Button Pressed Event with Cursor Logic
    on<CalculatorButtonPressed>((event, emit) {
      String currentEq = state.equation;
      int cursor = state.cursorPosition;

      // --- AC: Reset Everything ---
      if (event.buttonText == "AC") {
        emit(CalculatorState.initial().copyWith(isScientific: state.isScientific));
      }

      // --- Backspace: Delete character before cursor ---
      else if (event.buttonText == "⌫") {
        if (currentEq.isNotEmpty && cursor > 0) {
          // Cursor ke peeche wala hissa aur aage wala hissa join karein
          final newEq = currentEq.substring(0, cursor - 1) + currentEq.substring(cursor);
          emit(state.copyWith(
            equation: newEq,
            cursorPosition: cursor - 1,
          ));
        }
      }

      // --- Equal: Evaluate ---
      else if (event.buttonText == "=") {
        final result = _evaluateAdvanced(currentEq);
        emit(state.copyWith(result: result));
      }

      // --- Character Input: Insert at cursor position ---
      else {
        String input = event.buttonText;
        if (["sin", "cos", "tan", "log", "ln", "√"].contains(input)) {
          input = "$input(";
        }

        // Equation ke beech mein text insert karna
        final newEq = currentEq.substring(0, cursor) + input + currentEq.substring(cursor);

        emit(state.copyWith(
          equation: newEq,
          cursorPosition: cursor + input.length,
        ));
      }
    });
  }

  String _evaluateAdvanced(String expression) {
    if (expression.isEmpty) return "0";
    try {
      String finalExpression = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('√', 'sqrt')
          .replaceAll('log', 'log10');

      // Basic parenthesis balancing (optional but helpful)
      int openBrackets = '('.allMatches(finalExpression).length;
      int closeBrackets = ')'.allMatches(finalExpression).length;
      while (openBrackets > closeBrackets) {
        finalExpression += ')';
        closeBrackets++;
      }

      Parser p = Parser();
      Expression exp = p.parse(finalExpression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      if (eval.isInfinite || eval.isNaN) return "Error";

      if (eval == eval.toInt()) {
        return eval.toInt().toString();
      }
      return eval.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0*$'), '');
    } catch (e) {
      return "Error";
    }
  }
}