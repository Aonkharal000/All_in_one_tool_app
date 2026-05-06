import 'package:equatable/equatable.dart';

class QREntity extends Equatable {
  final String content; // URL ya Text jo QR mein convert hoga
  final double size;    // QR ka size

  const QREntity({
    required this.content,
    this.size = 200.0,
  });

  @override
  List<Object?> get props => [content, size];
}