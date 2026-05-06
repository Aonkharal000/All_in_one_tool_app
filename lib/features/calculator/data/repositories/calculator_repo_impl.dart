import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

abstract class CalculatorRepository {
  String calculate(String expression);
}

class CalculatorRepoImpl implements CalculatorRepository {
  @override
  String calculate(String expression) {
    try {

      String finalExpression = expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('π', math.pi.toString())
          .replaceAll('e', math.e.toString())
          .replaceAll('√', 'sqrt');



      Parser p = Parser();
      Expression exp = p.parse(finalExpression);
      ContextModel cm = ContextModel();

      double eval = exp.evaluate(EvaluationType.REAL, cm);


      if (eval.isInfinite || eval.isNaN) return "Error";


      if (eval == eval.toInt()) {
        return eval.toInt().toString();
      }


      String res = eval.toStringAsFixed(8);


      return res.replaceFirst(RegExp(r'\.?0*$'), '');

    } catch (e) {
      return "Error";
    }
  }
}