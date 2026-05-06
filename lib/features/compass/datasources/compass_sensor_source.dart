import 'package:flutter_compass/flutter_compass.dart' as geo;

// 1. Abstract Interface
abstract class CompassSensorSource {
  Stream<geo.CompassEvent?> get compassStream;
}

// 2. Concrete Implementation
class CompassSensorSourceImpl implements CompassSensorSource {

  @override
  Stream<geo.CompassEvent?> get compassStream {
    final stream = geo.FlutterCompass.events;

    if (stream == null) {
      throw Exception("Compass sensor hardware not available on this device.");
    }

    return stream;
  }
}