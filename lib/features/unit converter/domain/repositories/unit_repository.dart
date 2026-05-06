import '../entities/conversion_entity.dart';

abstract class UnitRepository {
  /// Yeh method input value ko select kiye gaye units ke mutabiq convert karega.
  double convert(ConversionEntity conversion);
}