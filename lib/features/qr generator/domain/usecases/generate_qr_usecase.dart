import '../entities/qr_entity.dart';
import '../repositories/qr_repository.dart';

class GenerateQRUseCase {
  final QRRepository repository;

  GenerateQRUseCase(this.repository);

  // Execute method jo UI (Bloc) call karega
  Future<String> execute(QREntity qrEntity) async {
    if (qrEntity.content.isEmpty) {
      throw Exception("Content cannot be empty");
    }
    return await repository.generateQRCode(qrEntity);
  }
}