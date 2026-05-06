import '../entities/qr_result.dart';
import '../repositories/qr_repository.dart';

class ScanFromGallery {
  final QrRepository repository;
  ScanFromGallery(this.repository);

  Future<QrResult?> call() async {
    return await repository.scanFromGallery();
  }
}