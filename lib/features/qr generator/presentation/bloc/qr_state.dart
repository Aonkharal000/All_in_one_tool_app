import 'package:equatable/equatable.dart';

abstract class QRState extends Equatable {
  const QRState();
  @override
  List<Object?> get props => [];
}

class QRInitial extends QRState {}
class QRLoading extends QRState {}
class QRSuccess extends QRState {
  final String qrData;
  const QRSuccess(this.qrData);
  @override
  List<Object?> get props => [qrData];
}
class QRError extends QRState {
  final String message;
  const QRError(this.message);
}