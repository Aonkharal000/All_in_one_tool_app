import '../../domain/entities/qr_entity.dart';

class QRModel extends QREntity {
  const QRModel({required super.content, super.size});

  // Agar kabhi API se QR data aaye toh uske liye factory
  factory QRModel.fromJson(Map<String, dynamic> json) {
    return QRModel(
      content: json['content'],
      size: json['size']?.toDouble() ?? 200.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'size': size,
    };
  }
}