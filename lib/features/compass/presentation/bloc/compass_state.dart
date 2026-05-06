import 'package:equatable/equatable.dart';

abstract class CompassState extends Equatable {
  const CompassState();

  @override
  List<Object?> get props => [];
}

/// Initial state when the bloc is first created
class CompassInitial extends CompassState {}

/// State when we are waiting for permission or sensor initialization
class CompassLoading extends CompassState {}

/// State for when the compass is active and receiving data
class CompassLoaded extends CompassState {
  final double heading;
  final String cardinal;
  final double accuracy; // New: Important for showing if the sensor needs calibration

  const CompassLoaded({
    required this.heading,
    required this.cardinal,
    this.accuracy = 0.0,
  });

  @override
  List<Object?> get props => [heading, cardinal, accuracy];
}

/// State for handling errors (e.g., No Magnetometer sensor found)
class CompassError extends CompassState {
  final String message;
  const CompassError(this.message);

  @override
  List<Object?> get props => [message];
}

/// State for handling permission-specific issues
class CompassPermissionDenied extends CompassState {
  final bool isPermanent;
  const CompassPermissionDenied({this.isPermanent = false});

  @override
  List<Object?> get props => [isPermanent];
}