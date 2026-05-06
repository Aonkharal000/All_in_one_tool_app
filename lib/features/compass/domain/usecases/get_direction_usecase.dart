import 'package:flutter_compass/flutter_compass.dart' as geo;
import '../repositories/compass_repository.dart';

class GetDirectionUseCase {
  final CompassRepository repository;
  GetDirectionUseCase(this.repository);

  Stream<geo.CompassEvent?> execute() {
    return repository.getDirectionStream();
  }
}