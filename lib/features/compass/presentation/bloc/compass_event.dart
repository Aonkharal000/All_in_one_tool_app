import 'package:equatable/equatable.dart';

abstract class CompassEvent extends Equatable {
  const CompassEvent();

  @override
  List<Object?> get props => [];
}

/// Jab Compass screen open ho to sensor aur location ki listening start karne ke liye
class StartListeningCompass extends CompassEvent {
  const StartListeningCompass();
}

/// Jab sensor se naya heading (angle) data aaye
class UpdateCompassDirection extends CompassEvent {
  final double heading;

  const UpdateCompassDirection(this.heading);

  @override
  List<Object?> get props => [heading];
}

/// Jab location change ho to coordinates update karne ke liye (UI ke liye)
class UpdateLocationCoordinates extends CompassEvent {
  final double latitude;
  final double longitude;

  const UpdateLocationCoordinates({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Sensors ko calibrate karne ka event trigger karne ke liye (UI button ke liye)
class CalibrateCompass extends CompassEvent {
  const CalibrateCompass();
}

/// Screen close hone par ya manually sensors ko stop karne ke liye
class StopListeningCompass extends CompassEvent {
  const StopListeningCompass();
}