import '../../domain/entities/qr_result.dart';

class QrModel extends QrResult {
  QrModel({required super.code, required super.timestamp});

  factory QrModel.fromRaw(String code) {
    return QrModel(code: code, timestamp: DateTime.now());
  }
}