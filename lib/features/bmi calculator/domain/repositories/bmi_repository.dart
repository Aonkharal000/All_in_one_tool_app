// domain/repositories/bmi_repository.dart

import '../entities/bmi_result_entity.dart';

abstract class BMIRepository {

  BMIResultEntity calculateBMI({
    required double height,
    required double weight,
    required int age,
    required String gender,
  });
}