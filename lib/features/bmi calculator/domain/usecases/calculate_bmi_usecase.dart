import '../entities/bmi_result_entity.dart';
import '../repositories/bmi_repository.dart';

class CalculateBMIUseCase {
  final BMIRepository repository;

  CalculateBMIUseCase(this.repository);

  /// 'call' method allows the use case to be invoked like a function.
  /// Example: sl<CalculateBMIUseCase>()(height: 180, weight: 75, age: 25, gender: 'Male');
  BMIResultEntity call({
    required double height,
    required double weight,
    required int age,
    required String gender,
  }) {
    return repository.calculateBMI(
      height: height,
      weight: weight,
      age: age,
      gender: gender,
    );
  }
}