import '../entities/qr_entity.dart';

abstract class QRRepository {
  // QR code image path ya data return karne ke liye contract
  Future<String> generateQRCode(QREntity qrEntity);

  // Future mein download ya share logic ke liye:
  Future<bool> saveQRCode(String filePath);
}