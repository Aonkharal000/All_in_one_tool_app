import '../entities/qr_result.dart';

abstract class QrRepository {
  Future<QrResult?> scanFromGallery();
// Camera scan logic repository level par handle hota hai
}