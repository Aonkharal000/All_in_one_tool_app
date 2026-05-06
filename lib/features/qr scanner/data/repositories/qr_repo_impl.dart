import '../../domain/entities/qr_result.dart';
import '../../domain/repositories/qr_repository.dart';
import '../datasources/qr_camera_source.dart';
import '../models/qr_model.dart';

class QrRepoImpl implements QrRepository {
  final QrCameraSource cameraSource;
  QrRepoImpl(this.cameraSource);

  @override
  Future<QrResult?> scanFromGallery() async {
    final code = await cameraSource.pickAndScan();
    return code != null ? QrModel.fromRaw(code) : null;
  }
}