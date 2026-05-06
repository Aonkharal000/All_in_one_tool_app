import 'package:equatable/equatable.dart';

abstract class QREvent extends Equatable {
  const QREvent();
  @override
  List<Object?> get props => [];
}

class GenerateQR extends QREvent {
  final String text;
  const GenerateQR(this.text);
  @override
  List<Object?> get props => [text];
}

class DownloadQR extends QREvent {}