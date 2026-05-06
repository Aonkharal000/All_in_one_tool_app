import '../entities/conversion_entity.dart';
import '../repositories/unit_repository.dart';

class GetConvertedUnit {
  final UnitRepository repository;

  // Constructor bilkul sahi hai, DI ke liye ye zaroori hai
  GetConvertedUnit(this.repository);

  // 'call' method use karne se aap usecase ko direct call kar sakte hain: usecase(params)
  double call(ConversionEntity params) {
    try {
      // Logic repository ke paas hai, jo ke sahi approach hai
      final result = repository.convert(params);

      // Extra Safety: Check karein result valid hai ya nahi
      return result.isFinite ? result : 0.0;
    } catch (e) {
      // Agar calculation mein koi error aaye (e.g. Division by zero)
      print("UseCase Error: $e");
      return 0.0;
    }
  }
}