import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/calculate_bmi_usecase.dart';
import 'bmi_event.dart';
import 'bmi_state.dart';

class BMIBloc extends Bloc<BMIEvent, BMIState> {
  final CalculateBMIUseCase calculateBMIUseCase;

  BMIBloc({required this.calculateBMIUseCase}) : super(const BMIInitial()) {
    on<CalculateBMIEvent>(_onCalculateBMI);
  }

  void _onCalculateBMI(CalculateBMIEvent event, Emitter<BMIState> emit) {
    try {
      emit(const BMILoading());

      double heightInCm = event.height;
      double weightInKg = event.weight;

      // --- Unit Conversion Logic ---
      // If the user input is in Imperial (Inches/Lbs), convert to Metric for the Repository
      if (!event.isMetric) {
        // Inches to Cm: inches * 2.54
        heightInCm = event.height * 2.54;
        // Pounds to Kg: lbs / 2.205
        weightInKg = event.weight / 2.205;
      }

      // Input Validation
      if (heightInCm <= 0 || weightInKg <= 0) {
        emit(const BMIError("Please enter valid height and weight values."));
        return;
      }

      // Using the .call() shorthand from your updated UseCase
      final result = calculateBMIUseCase(
        height: heightInCm,
        weight: weightInKg,
        age: event.age,
        gender: event.gender,
      );

      emit(BMISuccess(result));
    } catch (e) {
      emit(BMIError("Calculation failed: ${e.toString()}"));
    }
  }
}