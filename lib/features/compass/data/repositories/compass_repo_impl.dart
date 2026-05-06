import 'package:flutter_compass/flutter_compass.dart' as geo;
import '../../datasources/compass_sensor_source.dart';
import '../../domain/repositories/compass_repository.dart';


class CompassRepoImpl implements CompassRepository {
  final CompassSensorSource sensorSource;
  CompassRepoImpl(this.sensorSource);

  @override
  Stream<geo.CompassEvent?> getDirectionStream() {
    return sensorSource.compassStream;
  }
}