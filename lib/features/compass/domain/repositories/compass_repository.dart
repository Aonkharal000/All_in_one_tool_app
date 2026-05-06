import 'package:flutter_compass/flutter_compass.dart' as geo;

abstract class CompassRepository {
  Stream<geo.CompassEvent?> getDirectionStream();
}